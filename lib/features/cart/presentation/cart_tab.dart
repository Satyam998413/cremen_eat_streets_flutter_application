import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/pricing_gst_cart.dart';
import '../../../core/widgets/product_image.dart';
import '../../../core/widgets/tactile_stepper.dart';
import '../../catalog/presentation/catalog_cubit.dart';
import '../../checkout/presentation/checkout_screen.dart';
import 'cart_cubit.dart';

class CartTab extends StatelessWidget {
  const CartTab({super.key, required this.onBrowseShop});
  final VoidCallback onBrowseShop;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Your Cart',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              if (state.items.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => context.read<CartCubit>().clearCart(),
                child: const Text('Clear'),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shopping_bag_outlined,
                        size: 64, color: AppColors.textMuted),
                    const SizedBox(height: 12),
                    const Text(
                      'Your CremenKart bag is empty',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Add Surat street food, packaged snacks, or merch to get started.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: onBrowseShop,
                      child: const Text('Browse Menu'),
                    ),
                  ],
                ),
              ),
            );
          }

          final brand = context.select((CatalogCubit c) => c.state.brand);
          final toFreeShipping = state.amountToFreeShipping;
          final toMinRetail = state.tier == PricingTier.retail
              ? state.itemsToRetailMinimum
              : null;
          final gst = PricingCartUtils.calculateOrderGst(
            subtotal: state.subtotal,
            brand: brand,
            fulfillmentType: state.hasShippableItem ? 'shipping' : 'pickup',
          );

          return Column(
            children: [
              if (toFreeShipping != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Add ${PricingCartUtils.formatInr(toFreeShipping)} more to unlock FREE shipping!',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              if (toMinRetail != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accentGold.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Minimum ${PricingCartUtils.retailMinQuantity} items required for retail checkout ($toMinRetail more needed).',
                    style: const TextStyle(
                      color: AppColors.espresso,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: state.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final item = state.items[idx];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 68,
                              height: 68,
                              child: ProductImage(
                                imageUrl: item.imageUrl,
                                fallbackAssetPath: item.fallbackAssetPath,
                                borderRadius: 12,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.productName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  if (item.variantLabel != null)
                                    Text(
                                      item.variantLabel!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    PricingCartUtils.formatInr(item.lineTotal),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TactileStepper(
                              value: item.quantity,
                              min: 0,
                              compact: true,
                              onChanged: (next) => context
                                  .read<CartCubit>()
                                  .updateQuantity(item.lineKey, next),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  border: Border(
                    top: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal',
                            style: TextStyle(color: AppColors.textMuted)),
                        Text(
                          PricingCartUtils.formatInr(state.subtotal),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    if (gst.enabled) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Est. GST (${gst.rate.toStringAsFixed(0)}%)',
                            style: const TextStyle(color: AppColors.textMuted),
                          ),
                          Text(
                            PricingCartUtils.formatInr(gst.gstAmount),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: toMinRetail != null
                            ? null
                            : () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const CheckoutScreen(),
                                  ),
                                ),
                        child: const Text('Proceed to Checkout'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
