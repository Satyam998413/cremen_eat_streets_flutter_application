import 'package:cremen_eatstreet_shop_application/core/models/product.dart';
import 'package:cremen_eatstreet_shop_application/features/auth/presentation/auth_cubit.dart';
import 'package:cremen_eatstreet_shop_application/features/cart/presentation/cart_cubit.dart';
import 'package:cremen_eatstreet_shop_application/features/catalog/presentation/catalog_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CartCubit unit & persistence tests', () {
    const product = Product(
      id: 'p1',
      productType: ProductType.freshFood,
      slug: 'aloo-puri',
      name: 'Aloo Puri',
      basePrice: 20,
      requiresShipping: false,
      variants: [
        ProductVariant(label: 'Half', price: 20),
        ProductVariant(label: 'Full', price: 30),
      ],
    );

    test('merges same product+variant and separates different variants', () {
      final cubit = CartCubit();
      cubit.addProduct(product, variantLabel: 'Half', quantity: 1);
      cubit.addProduct(product, variantLabel: 'Half', quantity: 2);
      cubit.addProduct(product, variantLabel: 'Full', quantity: 1);

      expect(cubit.state.items.length, 2);
      expect(cubit.state.totalItems, 4);
      expect(cubit.state.subtotal, 90); // 3*20 + 1*30
    });

    test('updateQuantity(0) removes line and clearCart empties cart', () {
      final cubit = CartCubit();
      cubit.addProduct(product, variantLabel: 'Half', quantity: 2);
      final key = cubit.state.items.first.lineKey;

      cubit.updateQuantity(key, 0);
      expect(cubit.state.items, isEmpty);

      cubit.addProduct(product, variantLabel: 'Full', quantity: 1);
      cubit.clearCart();
      expect(cubit.state.items, isEmpty);
    });

    test('persists cart to SharedPreferences and restores on loadCart', () async {
      final cubit1 = CartCubit();
      cubit1.addProduct(product, variantLabel: 'Full', quantity: 3);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final cubit2 = CartCubit();
      await cubit2.loadCart();
      expect(cubit2.state.items.length, 1);
      expect(cubit2.state.totalItems, 3);
      expect(cubit2.state.subtotal, 90);
    });
  });

  group('CatalogCubit filtering tests', () {
    const items = [
      Product(
        id: '1',
        productType: ProductType.packaged,
        slug: 'patra',
        name: 'Surati Patra',
        basePrice: 120,
        isVeg: true,
        isSpicy: false,
      ),
      Product(
        id: '2',
        productType: ProductType.freshFood,
        slug: 'chinese-bhel',
        name: 'Chinese Bhel',
        basePrice: 30,
        isVeg: true,
        isSpicy: true,
      ),
      Product(
        id: '3',
        productType: ProductType.clothing,
        slug: 'hoodie',
        name: 'Cremen Hoodie',
        basePrice: 799,
        isVeg: true,
        isSpicy: false,
      ),
    ];

    test('filters by category, spicy flag, and search query', () {
      final cubit = CatalogCubit();
      cubit.emit(cubit.state.copyWith(products: items));

      expect(cubit.state.filteredProducts.length, 3);

      cubit.setCategory(ProductType.freshFood);
      expect(cubit.state.filteredProducts.map((p) => p.id), ['2']);

      cubit.setCategory(null);
      cubit.toggleSpicyOnly();
      expect(cubit.state.filteredProducts.map((p) => p.id), ['2']);

      cubit.toggleSpicyOnly();
      cubit.setSearchQuery('hoodie');
      expect(cubit.state.filteredProducts.map((p) => p.id), ['3']);
    });
  });

  group('AuthCubit guest flow tests', () {
    test('continueAsGuest emits AuthAuthenticated with isGuest true', () {
      final cubit = AuthCubit();
      cubit.continueAsGuest();
      expect(cubit.state, isA<AuthAuthenticated>());
      final auth = cubit.state as AuthAuthenticated;
      expect(auth.user.isGuest, isTrue);
      expect(auth.user.id, 'guest');
    });
  });
}
