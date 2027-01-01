import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/brand_settings.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/reel.dart';
import '../models/store_marketplace_link.dart';

class UserChannelRole {
  const UserChannelRole({
    this.isSales = false,
    this.isWholesale = false,
  });

  final bool isSales;
  final bool isWholesale;
}

class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  SupabaseClient get _client => Supabase.instance.client;

  Future<BrandSettings> fetchBrandSettings() async {
    try {
      final data = await _client
          .from('brand_settings')
          .select('*')
          .eq('id', 1)
          .maybeSingle();
      if (data == null) return const BrandSettings();
      return BrandSettings.fromJson(data);
    } catch (e) {
      debugPrint('fetchBrandSettings fallback: $e');
      return const BrandSettings();
    }
  }

  Future<List<Product>> fetchActiveProducts() async {
    final data = await _client
        .from('products')
        .select('*, product_media(*)')
        .eq('status', 'active')
        .order('sort_order', ascending: true)
        .order('created_at', ascending: false);

    return (data as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();
  }

  Future<List<StoreMarketplaceLink>> fetchStoreMarketplaceLinks() async {
    try {
      final data = await _client
          .from('store_marketplace_links')
          .select('*')
          .order('sort_order', ascending: true);
      return (data as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(StoreMarketplaceLink.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchStoreMarketplaceLinks skipped: $e');
      return const [];
    }
  }

  Future<List<ReelModel>> fetchActiveReels() async {
    try {
      final data = await _client
          .from('reels')
          .select('*')
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .limit(20);
      return (data as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ReelModel.fromJson)
          .toList();
    } catch (e) {
      debugPrint('fetchActiveReels skipped: $e');
      return const [];
    }
  }

  Future<List<OrderModel>> fetchMyOrders() async {
    final user = _client.auth.currentUser;
    if (user == null) return const [];

    final data = await _client
        .from('orders')
        .select('*, order_items(*)')
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return (data as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(OrderModel.fromJson)
        .toList();
  }

  Future<OrderModel?> fetchOrderByPublicToken(String publicToken) async {
    final res = await _client.rpc(
      'get_order_by_public_token',
      params: {'p_public_token': publicToken.trim()},
    );
    if (res == null) return null;
    if (res is Map<String, dynamic>) {
      return OrderModel.fromJson(res);
    }
    return null;
  }

  Future<UserChannelRole> fetchUserChannelRole() async {
    final user = _client.auth.currentUser;
    if (user == null) return const UserChannelRole();
    var isSales = false;
    var isWholesale = false;
    try {
      final sales = await _client
          .from('sales_profiles')
          .select('id')
          .eq('id', user.id)
          .eq('status', 'active')
          .maybeSingle();
      isSales = sales != null;
    } catch (_) {}
    try {
      final wholesale = await _client
          .from('wholesaler_profiles')
          .select('id')
          .eq('id', user.id)
          .eq('status', 'active')
          .maybeSingle();
      isWholesale = wholesale != null;
    } catch (_) {}
    return UserChannelRole(isSales: isSales, isWholesale: isWholesale);
  }
}
