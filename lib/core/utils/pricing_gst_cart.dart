import '../models/brand_settings.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

enum PricingTier { retail, wholesale }

class GstBreakdown {
  const GstBreakdown({
    required this.enabled,
    required this.rate,
    required this.gstAmount,
    required this.cgstAmount,
    required this.sgstAmount,
    required this.igstAmount,
    required this.isIntraState,
  });

  final bool enabled;
  final double rate;
  final double gstAmount;
  final double cgstAmount;
  final double sgstAmount;
  final double igstAmount;
  final bool isIntraState;
}

class PricingCartUtils {
  PricingCartUtils._();

  static const double freeShippingThreshold = 799;
  static const double shippingFee = 90;
  static const double suratShippingFee = 40;
  static const double localDeliveryFee = 40;
  static const int retailMinQuantity = 3;
  static const int wholesaleMinPackets = 20;
  static const double wholesaleUnderMinDeliveryFee = 60;

  static double round2(double value) => (value * 100).roundToDouble() / 100;

  static String formatInr(double amount) {
    final numVal = round2(amount);
    if (numVal == numVal.roundToDouble()) {
      return '₹${numVal.toInt()}';
    }
    return '₹${numVal.toStringAsFixed(2)}';
  }

  static bool isSuratCity(String? city) =>
      city != null && city.trim().toLowerCase() == 'surat';

  static bool cartHasShippableItem(List<CartItem> items) =>
      items.any((item) => item.requiresShipping);

  static double calcSubtotal(List<CartItem> items) =>
      round2(items.fold(0.0, (sum, item) => sum + item.lineTotal));

  static int calcItemCount(List<CartItem> items) =>
      items.fold(0, (sum, item) => sum + item.quantity);

  static double calcShippingFee(List<CartItem> items, String? city) {
    if (!cartHasShippableItem(items)) return 0;
    if (calcSubtotal(items) >= freeShippingThreshold) return 0;
    return isSuratCity(city) ? suratShippingFee : shippingFee;
  }

  static double? amountToFreeShipping(List<CartItem> items) {
    if (!cartHasShippableItem(items)) return null;
    final remaining = freeShippingThreshold - calcSubtotal(items);
    return remaining > 0 ? round2(remaining) : null;
  }

  static int? itemsToRetailMinimum(List<CartItem> items) {
    final remaining = retailMinQuantity - calcItemCount(items);
    return remaining > 0 ? remaining : null;
  }

  static double calcLocalDeliveryFee(String fulfillmentType, String? city) {
    if (fulfillmentType != 'local_delivery') return 0;
    return isSuratCity(city) ? localDeliveryFee : 0;
  }

  static double calcWholesaleDeliveryFee(List<CartItem> items) {
    return calcItemCount(items) >= wholesaleMinPackets
        ? 0
        : wholesaleUnderMinDeliveryFee;
  }

  static double resolveUnitPrice(
    Product product,
    String? variantLabel, {
    PricingTier tier = PricingTier.retail,
  }) {
    final isWholesale = tier == PricingTier.wholesale;
    if (variantLabel != null && variantLabel.isNotEmpty) {
      final matches = product.variants.where((v) => v.label == variantLabel);
      if (matches.isNotEmpty) {
        final v = matches.first;
        return isWholesale ? (v.wholesalePrice ?? v.price) : v.price;
      }
    }
    return isWholesale
        ? (product.wholesalePrice ?? product.basePrice)
        : product.basePrice;
  }

  static double? resolveCompareAtPrice(Product product, String? variantLabel) {
    if (variantLabel != null && variantLabel.isNotEmpty) {
      final matches = product.variants.where((v) => v.label == variantLabel);
      if (matches.isNotEmpty) {
        return matches.first.compareAtPrice ?? product.compareAtPrice;
      }
    }
    return product.compareAtPrice;
  }

  static int? discountPercent(double unitPrice, double? compareAtPrice) {
    if (compareAtPrice == null || compareAtPrice <= unitPrice) return null;
    return (((compareAtPrice - unitPrice) / compareAtPrice) * 100).round();
  }

  static bool isIntraStateGujarat({
    required String fulfillmentType,
    String? state,
  }) {
    if (fulfillmentType == 'pickup' || fulfillmentType == 'local_delivery') {
      return true;
    }
    if (state == null || state.trim().isEmpty) return true;
    final normalized = state.trim().toLowerCase();
    return normalized == 'gujarat' || normalized == 'gj' || normalized == '24';
  }

  static GstBreakdown calculateOrderGst({
    required double subtotal,
    required BrandSettings brand,
    required String fulfillmentType,
    String? state,
  }) {
    final baseSubtotal = round2(subtotal);
    if (!brand.gstEnabled || brand.gstRate <= 0 || baseSubtotal <= 0) {
      return const GstBreakdown(
        enabled: false,
        rate: 0,
        gstAmount: 0,
        cgstAmount: 0,
        sgstAmount: 0,
        igstAmount: 0,
        isIntraState: true,
      );
    }

    final gstAmount = round2((baseSubtotal * brand.gstRate) / 100);
    final intraState = isIntraStateGujarat(
      fulfillmentType: fulfillmentType,
      state: state,
    );

    if (intraState) {
      final cgst = round2(gstAmount / 2);
      final sgst = round2(gstAmount - cgst);
      return GstBreakdown(
        enabled: true,
        rate: brand.gstRate,
        gstAmount: gstAmount,
        cgstAmount: cgst,
        sgstAmount: sgst,
        igstAmount: 0,
        isIntraState: true,
      );
    }

    return GstBreakdown(
      enabled: true,
      rate: brand.gstRate,
      gstAmount: gstAmount,
      cgstAmount: 0,
      sgstAmount: 0,
      igstAmount: gstAmount,
      isIntraState: false,
    );
  }
}
