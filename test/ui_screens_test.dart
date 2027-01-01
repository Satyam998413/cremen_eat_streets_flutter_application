import 'package:cremen_eatstreet_shop_application/core/models/product.dart';
import 'package:cremen_eatstreet_shop_application/core/models/reel.dart';
import 'package:cremen_eatstreet_shop_application/core/widgets/tactile_stepper.dart';
import 'package:cremen_eatstreet_shop_application/features/auth/presentation/auth_cubit.dart';
import 'package:cremen_eatstreet_shop_application/features/auth/presentation/login_screen.dart';
import 'package:cremen_eatstreet_shop_application/features/cart/presentation/cart_cubit.dart';
import 'package:cremen_eatstreet_shop_application/features/cart/presentation/cart_tab.dart';
import 'package:cremen_eatstreet_shop_application/features/catalog/presentation/catalog_cubit.dart';
import 'package:cremen_eatstreet_shop_application/features/catalog/presentation/widgets/reels_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('TactileStepper respects min/max bounds and fires onChanged', (
    tester,
  ) async {
    var value = 1;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => TactileStepper(
              value: value,
              min: 1,
              max: 3,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      ),
    );

    // Cannot decrement below min=1
    await tester.tap(find.byIcon(Icons.remove_rounded));
    await tester.pump();
    expect(value, 1);

    // Increment to 2 and 3, then clamped at max=3
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pump();
    expect(value, 2);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pump();
    expect(value, 3);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pump();
    expect(value, 3);
  });

  testWidgets('LoginScreen renders Google button and guest browse action', (
    tester,
  ) async {
    final authCubit = AuthCubit();
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: authCubit,
          child: const LoginScreen(),
        ),
      ),
    );

    expect(find.text('CremenKart'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Browse Menu as Guest →'), findsOneWidget);

    await tester.ensureVisible(find.text('Browse Menu as Guest →'));
    await tester.tap(find.text('Browse Menu as Guest →'));
    await tester.pump();
    expect(authCubit.state, isA<AuthAuthenticated>());
  });

  testWidgets('CartTab enforces minimum 3 items before enabling checkout', (
    tester,
  ) async {
    final cartCubit = CartCubit();
    final catalogCubit = CatalogCubit();
    const snack = Product(
      id: 'p1',
      productType: ProductType.packaged,
      slug: 'chakali',
      name: 'Golden Chakali',
      basePrice: 100,
    );
    cartCubit.addProduct(snack, quantity: 2);

    await tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cartCubit),
            BlocProvider.value(value: catalogCubit),
          ],
          child: CartTab(onBrowseShop: () {}),
        ),
      ),
    );

    expect(
      find.textContaining('Minimum 3 items required for retail checkout'),
      findsOneWidget,
    );

    final btn = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Proceed to Checkout'),
    );
    expect(btn.onPressed, isNull);

    // Add 1 more item to reach 3
    cartCubit.addProduct(snack, quantity: 1);
    await tester.pump();

    final enabledBtn = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Proceed to Checkout'),
    );
    expect(enabledBtn.onPressed, isNotNull);
  });

  testWidgets('ReelsStrip hides completely when empty and shows NEW on latest', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ReelsStrip(reels: [])),
      ),
    );
    expect(find.text('Fresh Kitchen Reels'), findsNothing);

    final reels = [
      ReelModel(
        id: 'r1',
        title: 'Morning Aloo Puri',
        videoPath: 'reels/1.mp4',
        createdAt: DateTime(2027, 1, 2),
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ReelsStrip(reels: reels)),
      ),
    );
    expect(find.text('Fresh Kitchen Reels'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
    expect(find.text('Morning Aloo Puri'), findsOneWidget);
  });
}
