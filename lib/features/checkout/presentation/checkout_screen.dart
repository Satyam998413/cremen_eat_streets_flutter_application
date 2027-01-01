import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../../core/services/ad_manager_service.dart';
import '../../../core/services/checkout_api_service.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/utils/pricing_gst_cart.dart';
import '../../auth/presentation/auth_cubit.dart';
import '../../cart/presentation/cart_cubit.dart';
import '../../catalog/presentation/catalog_cubit.dart';
import '../../orders/presentation/orders_cubit.dart';
import '../../profile/presentation/profile_cubit.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _line1Ctrl = TextEditingController();
  final _cityCtrl = TextEditingController(text: 'Surat');
  final _stateCtrl = TextEditingController(text: 'Gujarat');
  final _pincodeCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  late final Razorpay _razorpay;
  String _fulfillmentType = 'shipping';
  bool _noReturnAck = false;
  bool _submitting = false;
  String? _pendingOrderId;
  double _pendingTotal = 0;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (_) {});

    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated && !authState.user.isGuest) {
      _nameCtrl.text = authState.user.fullName;
      _emailCtrl.text = authState.user.email;
    }

    final savedProfile = context.read<ProfileCubit>().state.profile;
    if (savedProfile.fullName.isNotEmpty) {
      _nameCtrl.text = savedProfile.fullName;
    }
    if (savedProfile.phone.isNotEmpty) {
      _phoneCtrl.text = savedProfile.phone;
    }
    if (savedProfile.addressLine1.isNotEmpty) {
      _line1Ctrl.text = savedProfile.addressLine1;
    }
    if (savedProfile.city.isNotEmpty) {
      _cityCtrl.text = savedProfile.city;
    }
    if (savedProfile.stateName.isNotEmpty) {
      _stateCtrl.text = savedProfile.stateName;
    }
    if (savedProfile.pincode.isNotEmpty) {
      _pincodeCtrl.text = savedProfile.pincode;
    }

    final hasShippable = context.read<CartCubit>().state.hasShippableItem;
    _fulfillmentType = hasShippable ? 'shipping' : 'local_delivery';
  }

  @override
  void dispose() {
    _razorpay.clear();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _line1Ctrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _onPaymentSuccess(PaymentSuccessResponse response) async {
    final orderId = _pendingOrderId;
    if (orderId == null) return;
    try {
      final token = await CheckoutApiService.instance.verifyPayment(
        orderId: orderId,
        razorpayOrderId: response.orderId ?? '',
        razorpayPaymentId: response.paymentId ?? '',
        razorpaySignature: response.signature ?? '',
      );
      if (!mounted) return;
      context.read<CartCubit>().clearCart();
      context.read<OrdersCubit>().loadMyOrders();
      await FirebaseService.instance.logPurchase(
        transactionId: orderId,
        total: _pendingTotal,
      );
      AdManagerService.instance.maybeShowInterstitial();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Order Confirmed!'),
          content: Text(
            'Thank you for ordering with CremenKart.\nTracking Token: $token',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Verification failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _onPaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _submitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(response.message ?? 'Payment cancelled or failed.'),
      ),
    );
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_noReturnAck) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please acknowledge the no-return policy.')),
      );
      return;
    }

    final cart = context.read<CartCubit>().state;
    final brand = context.read<CatalogCubit>().state.brand;
    final subtotal = cart.subtotal;
    final city = _cityCtrl.text.trim();
    final stateName = _stateCtrl.text.trim();

    final fee = _fulfillmentType == 'shipping'
        ? PricingCartUtils.calcShippingFee(cart.items, city)
        : PricingCartUtils.calcLocalDeliveryFee(_fulfillmentType, city);
    final gst = PricingCartUtils.calculateOrderGst(
      subtotal: subtotal,
      brand: brand,
      fulfillmentType: _fulfillmentType,
      state: stateName,
    );
    _pendingTotal = PricingCartUtils.round2(subtotal + fee + gst.gstAmount);

    setState(() => _submitting = true);
    try {
      final res = await CheckoutApiService.instance.createOrder(
        items: cart.items,
        customerName: _nameCtrl.text,
        customerPhone: _phoneCtrl.text,
        customerEmail: _emailCtrl.text,
        fulfillmentType: _fulfillmentType,
        shippingAddress: _fulfillmentType == 'pickup'
            ? null
            : {
                'line1': _line1Ctrl.text.trim(),
                'city': city,
                'state': stateName,
                'pincode': _pincodeCtrl.text.trim(),
              },
        notes: _notesCtrl.text,
        noReturnAck: _noReturnAck,
        channel: cart.tier == PricingTier.wholesale ? 'wholesale' : 'retail',
      );
      _pendingOrderId = res.orderId;

      _razorpay.open({
        'key': res.keyId,
        'amount': res.amountPaise,
        'name': 'CremenKart',
        'order_id': res.razorpayOrderId,
        'description': 'Order ${res.orderNumber}',
        'prefill': {
          'name': _nameCtrl.text.trim(),
          'contact': _phoneCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
        },
        'theme': {'color': '#EA580C'},
      });
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartCubit>().state;
    final brand = context.watch<CatalogCubit>().state.brand;
    final city = _cityCtrl.text;
    final stateName = _stateCtrl.text;

    final deliveryFee = _fulfillmentType == 'shipping'
        ? PricingCartUtils.calcShippingFee(cart.items, city)
        : PricingCartUtils.calcLocalDeliveryFee(_fulfillmentType, city);
    final gst = PricingCartUtils.calculateOrderGst(
      subtotal: cart.subtotal,
      brand: brand,
      fulfillmentType: _fulfillmentType,
      state: stateName,
    );
    final total = PricingCartUtils.round2(
      cart.subtotal + deliveryFee + gst.gstAmount,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            const Text(
              'Fulfillment',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [
                if (cart.hasShippableItem)
                  const ButtonSegment(
                    value: 'shipping',
                    label: Text('Shipping'),
                  )
                else
                  const ButtonSegment(
                    value: 'local_delivery',
                    label: Text('Surat Delivery'),
                  ),
                const ButtonSegment(value: 'pickup', label: Text('Pickup')),
              ],
              selected: {_fulfillmentType},
              onSelectionChanged: (s) =>
                  setState(() => _fulfillmentType = s.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Mobile Number *'),
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'Enter valid 10-digit mobile'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration:
                  const InputDecoration(labelText: 'Email (for receipt)'),
            ),
            if (_fulfillmentType != 'pickup') ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _line1Ctrl,
                decoration:
                    const InputDecoration(labelText: 'Street / House No. *'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Address is required'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cityCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(labelText: 'City *'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'City required';
                        }
                        if (_fulfillmentType == 'local_delivery' &&
                            !PricingCartUtils.isSuratCity(v)) {
                          return 'Surat only';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _stateCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(labelText: 'State *'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'State required'
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pincodeCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Pincode *'),
                validator: (v) => (v == null || v.trim().length != 6)
                    ? 'Enter 6-digit pincode'
                    : null,
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              decoration:
                  const InputDecoration(labelText: 'Order Notes (optional)'),
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _SummaryRow(
                      'Subtotal',
                      PricingCartUtils.formatInr(cart.subtotal),
                    ),
                    _SummaryRow(
                      'Delivery / Shipping',
                      deliveryFee == 0
                          ? 'FREE'
                          : PricingCartUtils.formatInr(deliveryFee),
                    ),
                    if (gst.enabled) ...[
                      if (gst.isIntraState) ...[
                        _SummaryRow(
                          'CGST (${(gst.rate / 2).toStringAsFixed(1)}%)',
                          PricingCartUtils.formatInr(gst.cgstAmount),
                        ),
                        _SummaryRow(
                          'SGST (${(gst.rate / 2).toStringAsFixed(1)}%)',
                          PricingCartUtils.formatInr(gst.sgstAmount),
                        ),
                      ] else
                        _SummaryRow(
                          'IGST (${gst.rate.toStringAsFixed(0)}%)',
                          PricingCartUtils.formatInr(gst.igstAmount),
                        ),
                    ],
                    const Divider(),
                    _SummaryRow(
                      'Total Payable',
                      PricingCartUtils.formatInr(total),
                      bold: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            CheckboxListTile(
              value: _noReturnAck,
              onChanged: (v) => setState(() => _noReturnAck = v ?? false),
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'I acknowledge Cremen Enterprises food & snacks have a No-Return / No-Refund policy once dispatched.',
                style: TextStyle(fontSize: 12.5),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _submitting ? null : _placeOrder,
              child: _submitting
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text('Pay ${PricingCartUtils.formatInr(total)} via Razorpay'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
      fontSize: bold ? 16 : 13.5,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
