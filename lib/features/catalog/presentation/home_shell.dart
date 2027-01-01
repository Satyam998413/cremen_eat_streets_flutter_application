import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/ad_manager_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../cart/presentation/cart_cubit.dart';
import '../../cart/presentation/cart_tab.dart';
import '../../orders/presentation/orders_tab.dart';
import '../../profile/presentation/account_tab.dart';
import 'home_tab.dart';
import 'shop_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _switchTab(int idx) {
    setState(() => _index = idx);
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomeTab(onExploreShop: () => _switchTab(1)),
      const ShopTab(),
      CartTab(onBrowseShop: () => _switchTab(1)),
      const OrdersTab(),
      const AccountTab(),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_index != 0) {
          _switchTab(0);
          return;
        }
        AdManagerService.instance.maybeShowInterstitial(
          onComplete: () => SystemNavigator.pop(),
        );
      },
      child: Scaffold(
        body: IndexedStack(index: _index, children: tabs),
      bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
        builder: (context, cartState) {
          final count = cartState.totalItems;
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                ),
              ),
            ),
            child: NavigationBar(
              backgroundColor:
                  isDark ? AppColors.darkCard : AppColors.cardWhite,
              indicatorColor: isDark
                  ? AppColors.primary.withValues(alpha: 0.22)
                  : AppColors.primarySoft,
              selectedIndex: _index,
              onDestinationSelected: _switchTab,
              destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront_rounded),
                label: 'Shop',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.shopping_bag_rounded),
                ),
                label: 'Cart',
              ),
              const NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'Orders',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Account',
              ),
            ],
            ),
          );
        },
      ),
    ),
    );
  }
}
