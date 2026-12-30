import 'package:cremen_eatstreet_shop_application/core/models/brand_settings.dart';
import 'package:cremen_eatstreet_shop_application/core/models/cart_item.dart';
import 'package:cremen_eatstreet_shop_application/core/utils/pricing_gst_cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PricingCartUtils shipping & minimums', () {
    const packagedItem = CartItem(
      productId: 'p1',
      productName: 'Surati Patra',
      unitPrice: 120,
      quantity: 2,
      requiresShipping: true,
    );

    const freshItem = CartItem(
      productId: 'f1',
      productName: 'Aloo Puri',
      unitPrice: 30,
      quantity: 3,
      requiresShipping: false,
    );

    test('charges ₹40 shipping in Surat and ₹90 outside Surat below ₹799', () {
      expect(PricingCartUtils.calcShippingFee([packagedItem], 'Surat'), 40);
      expect(PricingCartUtils.calcShippingFee([packagedItem], 'Ahmedabad'), 90);
    });

    test('free shipping when subtotal reaches ₹799', () {
      final bigOrder = packagedItem.copyWith(quantity: 7); // 840
      expect(PricingCartUtils.calcShippingFee([bigOrder], 'Mumbai'), 0);
      expect(PricingCartUtils.amountToFreeShipping([bigOrder]), isNull);
    });

    test('fresh-food only cart has ₹0 shipping and ₹40 local delivery in Surat', () {
      expect(PricingCartUtils.calcShippingFee([freshItem], 'Surat'), 0);
      expect(
        PricingCartUtils.calcLocalDeliveryFee('local_delivery', 'Surat'),
        40,
      );
      expect(PricingCartUtils.calcLocalDeliveryFee('pickup', 'Surat'), 0);
    });

    test('retail minimum quantity is 3', () {
      expect(PricingCartUtils.itemsToRetailMinimum([packagedItem]), 1);
      expect(PricingCartUtils.itemsToRetailMinimum([freshItem]), isNull);
    });
  });

  group('PricingCartUtils GST calculation', () {
    const brand = BrandSettings(gstEnabled: true, gstRate: 5.0);

    test('splits 5% GST into CGST 2.5% + SGST 2.5% for Gujarat', () {
      final gst = PricingCartUtils.calculateOrderGst(
        subtotal: 1000,
        brand: brand,
        fulfillmentType: 'shipping',
        state: 'Gujarat',
      );
      expect(gst.enabled, isTrue);
      expect(gst.isIntraState, isTrue);
      expect(gst.gstAmount, 50);
      expect(gst.cgstAmount, 25);
      expect(gst.sgstAmount, 25);
      expect(gst.igstAmount, 0);
    });

    test('charges full 5% IGST for outside Gujarat shipping', () {
      final gst = PricingCartUtils.calculateOrderGst(
        subtotal: 1000,
        brand: brand,
        fulfillmentType: 'shipping',
        state: 'Maharashtra',
      );
      expect(gst.enabled, isTrue);
      expect(gst.isIntraState, isFalse);
      expect(gst.gstAmount, 50);
      expect(gst.cgstAmount, 0);
      expect(gst.sgstAmount, 0);
      expect(gst.igstAmount, 50);
    });
  });
}
