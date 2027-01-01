import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import '../models/cart_item.dart';

class CreateOrderResult {
  const CreateOrderResult({
    required this.orderId,
    required this.orderNumber,
    required this.publicToken,
    required this.razorpayOrderId,
    required this.amountPaise,
    required this.currency,
    required this.keyId,
  });

  final String orderId;
  final String orderNumber;
  final String publicToken;
  final String razorpayOrderId;
  final int amountPaise;
  final String currency;
  final String keyId;

  factory CreateOrderResult.fromJson(Map<String, dynamic> json) {
    return CreateOrderResult(
      orderId: (json['orderId'] as String?) ?? '',
      orderNumber: (json['orderNumber'] as String?) ?? '',
      publicToken: (json['publicToken'] as String?) ?? '',
      razorpayOrderId: (json['razorpayOrderId'] as String?) ?? '',
      amountPaise: (json['amount'] as int?) ?? 0,
      currency: (json['currency'] as String?) ?? 'INR',
      keyId: (json['keyId'] as String?) ?? AppConfig.razorpayKeyId,
    );
  }
}

class CheckoutApiService {
  CheckoutApiService._();
  static final CheckoutApiService instance = CheckoutApiService._();

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 25),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  Map<String, String> _authHeaders() {
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token == null || token.isEmpty) return const {};
    return {'Authorization': 'Bearer $token'};
  }

  Future<CreateOrderResult> createOrder({
    required List<CartItem> items,
    required String customerName,
    required String customerPhone,
    String? customerEmail,
    required String fulfillmentType,
    Map<String, dynamic>? shippingAddress,
    String? notes,
    bool noReturnAck = true,
    String channel = 'retail',
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/checkout/create-order/',
        options: Options(headers: _authHeaders()),
        data: {
          'items': items
              .map(
                (i) => {
                  'productId': i.productId,
                  'variantLabel': i.variantLabel,
                  'quantity': i.quantity,
                },
              )
              .toList(),
          'customerName': customerName.trim(),
          'customerEmail':
              (customerEmail ?? '').trim().isEmpty ? null : customerEmail!.trim(),
          'customerPhone': customerPhone.trim(),
          'fulfillmentType': fulfillmentType,
          'shippingAddress': shippingAddress,
          'notes': notes?.trim(),
          'noReturnAck': noReturnAck,
          'channel': channel,
        },
      );
      final body = response.data ?? <String, dynamic>{};
      return CreateOrderResult.fromJson(body);
    } on DioException catch (e) {
      final errMsg = (e.response?.data is Map<String, dynamic>)
          ? (e.response!.data['error'] as String?)
          : null;
      throw Exception(errMsg ?? 'Could not create order. Please try again.');
    }
  }

  Future<String> verifyPayment({
    required String orderId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/checkout/verify/',
        options: Options(headers: _authHeaders()),
        data: {
          'orderId': orderId,
          'razorpay_order_id': razorpayOrderId,
          'razorpay_payment_id': razorpayPaymentId,
          'razorpay_signature': razorpaySignature,
        },
      );
      final body = response.data ?? <String, dynamic>{};
      return (body['publicToken'] as String?) ?? '';
    } on DioException catch (e) {
      final errMsg = (e.response?.data is Map<String, dynamic>)
          ? (e.response!.data['error'] as String?)
          : null;
      throw Exception(errMsg ?? 'Payment verification failed.');
    }
  }
}
