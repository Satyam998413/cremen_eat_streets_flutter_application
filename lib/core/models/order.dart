import 'package:equatable/equatable.dart';

class OrderItemModel extends Equatable {
  const OrderItemModel({
    required this.id,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
    this.variantLabel,
  });

  final String id;
  final String productName;
  final String? variantLabel;
  final double unitPrice;
  final int quantity;
  final double lineTotal;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: (json['id'] as String?) ?? '',
      productName: (json['product_name'] as String?) ?? '',
      variantLabel: json['variant_label'] as String?,
      unitPrice: ((json['unit_price'] as num?) ?? 0).toDouble(),
      quantity: (json['quantity'] as int?) ?? 1,
      lineTotal: ((json['line_total'] as num?) ?? 0).toDouble(),
    );
  }

  @override
  List<Object?> get props => [id, productName, variantLabel, quantity, lineTotal];
}

class OrderModel extends Equatable {
  const OrderModel({
    required this.id,
    required this.publicToken,
    required this.orderNumber,
    required this.status,
    required this.paymentStatus,
    required this.fulfillmentType,
    required this.customerName,
    required this.customerPhone,
    required this.subtotal,
    required this.shippingFee,
    required this.total,
    required this.createdAt,
    this.customerEmail,
    this.gstEnabled = false,
    this.gstRate = 0,
    this.gstAmount = 0,
    this.cgstAmount = 0,
    this.sgstAmount = 0,
    this.igstAmount = 0,
    this.items = const [],
  });

  final String id;
  final String publicToken;
  final String orderNumber;
  final String status;
  final String paymentStatus;
  final String fulfillmentType;
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final double subtotal;
  final double shippingFee;
  final double total;
  final DateTime createdAt;
  final bool gstEnabled;
  final double gstRate;
  final double gstAmount;
  final double cgstAmount;
  final double sgstAmount;
  final double igstAmount;
  final List<OrderItemModel> items;

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['order_items'] as List<dynamic>?) ?? const [];
    return OrderModel(
      id: (json['id'] as String?) ?? '',
      publicToken: (json['public_token'] as String?) ?? '',
      orderNumber: (json['order_number'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'pending_payment',
      paymentStatus: (json['payment_status'] as String?) ?? 'pending',
      fulfillmentType: (json['fulfillment_type'] as String?) ?? 'shipping',
      customerName: (json['customer_name'] as String?) ?? '',
      customerPhone: (json['customer_phone'] as String?) ?? '',
      customerEmail: json['customer_email'] as String?,
      subtotal: ((json['subtotal'] as num?) ?? 0).toDouble(),
      shippingFee: ((json['shipping_fee'] as num?) ?? 0).toDouble(),
      total: ((json['total'] as num?) ?? 0).toDouble(),
      createdAt: DateTime.tryParse((json['created_at'] as String?) ?? '') ??
          DateTime.now(),
      gstEnabled: (json['gst_enabled'] as bool?) ?? false,
      gstRate: ((json['gst_rate'] as num?) ?? 0).toDouble(),
      gstAmount: ((json['gst_amount'] as num?) ?? 0).toDouble(),
      cgstAmount: ((json['cgst_amount'] as num?) ?? 0).toDouble(),
      sgstAmount: ((json['sgst_amount'] as num?) ?? 0).toDouble(),
      igstAmount: ((json['igst_amount'] as num?) ?? 0).toDouble(),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(OrderItemModel.fromJson)
          .toList(),
    );
  }

  @override
  List<Object?> get props => [id, orderNumber, status, paymentStatus, total];
}
