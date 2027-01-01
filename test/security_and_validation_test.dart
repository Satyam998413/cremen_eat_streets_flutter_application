import 'package:cremen_eatstreet_shop_application/core/config/app_config.dart';
import 'package:cremen_eatstreet_shop_application/core/models/brand_settings.dart';
import 'package:cremen_eatstreet_shop_application/core/models/order.dart';
import 'package:cremen_eatstreet_shop_application/core/models/product.dart';
import 'package:cremen_eatstreet_shop_application/core/models/store_marketplace_link.dart';
import 'package:cremen_eatstreet_shop_application/core/utils/pricing_gst_cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Security Level 1: Public Config & Secret Isolation', () {
    test('Supabase key is publishable/anon, never a service_role secret', () {
      expect(AppConfig.supabaseAnonKey, isNotEmpty);
      expect(AppConfig.supabaseAnonKey.startsWith('sb_secret_'), isFalse);
      expect(AppConfig.supabaseAnonKey.contains('service_role'), isFalse);
    });

    test('API and Supabase URLs use HTTPS in production defaults', () {
      expect(AppConfig.apiBaseUrl.startsWith('https://'), isTrue);
      expect(AppConfig.supabaseUrl.startsWith('https://'), isTrue);
    });

    test('Razorpay key is public key id only, never secret', () {
      expect(AppConfig.razorpayKeyId.startsWith('rzp_'), isTrue);
    });
  });

  group('Security Level 2: Input & URL Sanitization', () {
    test('ProductMedia.publicUrl normalizes leading slashes safely', () {
      const media = ProductMedia(
        id: 'm1',
        kind: 'image',
        storagePath: '///products/patra.png',
      );
      expect(
        media.publicUrl,
        '${AppConfig.supabaseUrl}/storage/v1/object/public/cremen_media/products/patra.png',
      );
    });

    test('ProductMedia.publicUrl preserves full https URLs', () {
      const media = ProductMedia(
        id: 'm2',
        kind: 'image',
        storagePath: 'https://cdn.cremen.in/patra.png',
      );
      expect(media.publicUrl, 'https://cdn.cremen.in/patra.png');
    });

    test('StoreMarketplaceLink.logoUrl returns null on blank path', () {
      const link = StoreMarketplaceLink(
        id: 'l1',
        platform: 'Amazon',
        url: 'https://amazon.in',
        logoPath: '   ',
      );
      expect(link.logoUrl, isNull);
    });

    test('OrderModel.fromJson handles missing/malformed fields gracefully', () {
      final order = OrderModel.fromJson(const {});
      expect(order.id, '');
      expect(order.status, 'pending_payment');
      expect(order.total, 0);
      expect(order.items, isEmpty);
    });
  });

  group('Security Level 3: Business Rule & Anti-Tamper Checks', () {
    test('isSuratCity enforces Surat-only local delivery strictly', () {
      expect(PricingCartUtils.isSuratCity('Surat'), isTrue);
      expect(PricingCartUtils.isSuratCity('  surat  '), isTrue);
      expect(PricingCartUtils.isSuratCity('Ahmedabad'), isFalse);
      expect(PricingCartUtils.isSuratCity(''), isFalse);
      expect(PricingCartUtils.isSuratCity(null), isFalse);
    });

    test('wholesale pricing falls back to retail when wholesalePrice is null', () {
      const product = Product(
        id: 'p1',
        productType: ProductType.packaged,
        slug: 'patra',
        name: 'Surati Patra',
        basePrice: 120,
        variants: [
          ProductVariant(label: '200g', price: 120),
        ],
      );
      expect(
        PricingCartUtils.resolveUnitPrice(
          product,
          '200g',
          tier: PricingTier.wholesale,
        ),
        120,
      );
    });

    test('GST calculation handles disabled state and odd paise rounding safely', () {
      const disabledBrand = BrandSettings(gstEnabled: false, gstRate: 5);
      final off = PricingCartUtils.calculateOrderGst(
        subtotal: 500,
        brand: disabledBrand,
        fulfillmentType: 'shipping',
        state: 'Gujarat',
      );
      expect(off.enabled, isFalse);
      expect(off.gstAmount, 0);

      const enabledBrand = BrandSettings(gstEnabled: true, gstRate: 5);
      final odd = PricingCartUtils.calculateOrderGst(
        subtotal: 99,
        brand: enabledBrand,
        fulfillmentType: 'shipping',
        state: 'GJ',
      );
      expect(odd.cgstAmount + odd.sgstAmount, closeTo(odd.gstAmount, 0.001));
    });
  });
}
