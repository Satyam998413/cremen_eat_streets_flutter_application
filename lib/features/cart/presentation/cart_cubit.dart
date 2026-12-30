import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/models/cart_item.dart';
import '../../../core/models/product.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/utils/pricing_gst_cart.dart';

class CartState extends Equatable {
  const CartState({
    this.items = const [],
    this.tier = PricingTier.retail,
  });

  final List<CartItem> items;
  final PricingTier tier;

  int get totalItems => PricingCartUtils.calcItemCount(items);
  double get subtotal => PricingCartUtils.calcSubtotal(items);
  bool get hasShippableItem => PricingCartUtils.cartHasShippableItem(items);
  double? get amountToFreeShipping =>
      PricingCartUtils.amountToFreeShipping(items);
  int? get itemsToRetailMinimum => PricingCartUtils.itemsToRetailMinimum(items);

  @override
  List<Object?> get props => [items, tier];
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  static const _storageKey = 'cremen_cart_v1';

  Future<void> loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as List<dynamic>;
      final items = decoded
          .whereType<Map<String, dynamic>>()
          .map(CartItem.fromJson)
          .where((i) => i.productId.isNotEmpty && i.quantity > 0)
          .toList();
      emit(CartState(items: items, tier: state.tier));
    } catch (_) {}
  }

  Future<void> _persist(List<CartItem> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  void setPricingTier(PricingTier tier) {
    emit(CartState(items: state.items, tier: tier));
  }

  void addProduct(
    Product product, {
    String? variantLabel,
    int quantity = 1,
  }) {
    final unitPrice = PricingCartUtils.resolveUnitPrice(
      product,
      variantLabel,
      tier: state.tier,
    );
    final compareAtPrice =
        PricingCartUtils.resolveCompareAtPrice(product, variantLabel);

    final newItem = CartItem(
      productId: product.id,
      productName: product.name,
      variantLabel: variantLabel,
      unitPrice: unitPrice,
      compareAtPrice: compareAtPrice,
      quantity: quantity,
      requiresShipping: product.requiresShipping,
      imageUrl: product.primaryImageUrl,
      fallbackAssetPath: product.fallbackAssetPath,
    );

    final next = List<CartItem>.from(state.items);
    final idx = next.indexWhere((e) => e.lineKey == newItem.lineKey);
    if (idx >= 0) {
      next[idx] = next[idx].copyWith(quantity: next[idx].quantity + quantity);
    } else {
      next.add(newItem);
    }
    emit(CartState(items: next, tier: state.tier));
    _persist(next);

    FirebaseService.instance.logAddToCart(
      itemId: product.id,
      itemName: product.name,
      price: unitPrice,
    );
  }

  void updateQuantity(String lineKey, int quantity) {
    final next = List<CartItem>.from(state.items);
    final idx = next.indexWhere((e) => e.lineKey == lineKey);
    if (idx < 0) return;
    if (quantity <= 0) {
      next.removeAt(idx);
    } else {
      next[idx] = next[idx].copyWith(quantity: quantity);
    }
    emit(CartState(items: next, tier: state.tier));
    _persist(next);
  }

  void clearCart() {
    emit(CartState(items: const [], tier: state.tier));
    _persist(const []);
  }
}
