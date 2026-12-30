import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/product.dart';
import '../../../core/services/ad_manager_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/pricing_gst_cart.dart';
import '../../../core/widgets/product_image.dart';
import '../../../core/widgets/shimmer_cards.dart';
import '../../cart/presentation/cart_cubit.dart';
import 'catalog_cubit.dart';
import 'product_detail_screen.dart';

class ShopTab extends StatelessWidget {
  const ShopTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Shop CremenKart',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (context, state) {
          final items = state.filteredProducts;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  onChanged: (q) =>
                      context.read<CatalogCubit>().setSearchQuery(q),
                  decoration: const InputDecoration(
                    hintText: 'Search snacks, bhel, aloo puri, merch...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: state.selectedType == null,
                      onSelected: (_) =>
                          context.read<CatalogCubit>().setCategory(null),
                    ),
                    const SizedBox(width: 8),
                    for (final type in ProductType.values) ...[
                      ChoiceChip(
                        label: Text(type.label),
                        selected: state.selectedType == type,
                        onSelected: (_) =>
                            context.read<CatalogCubit>().setCategory(type),
                      ),
                      const SizedBox(width: 8),
                    ],
                    FilterChip(
                      label: const Text('Pure Veg'),
                      selected: state.vegOnly,
                      onSelected: (_) =>
                          context.read<CatalogCubit>().toggleVegOnly(),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Spicy'),
                      selected: state.spicyOnly,
                      onSelected: (_) =>
                          context.read<CatalogCubit>().toggleSpicyOnly(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: state.isLoading && state.products.isEmpty
                    ? const ProductGridShimmer()
                    : items.isEmpty
                        ? const Center(
                            child: Text(
                              'No products match your filter.',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.72,
                            ),
                            itemCount: items.length,
                            itemBuilder: (context, idx) =>
                                _ShopGridCard(product: items[idx]),
                          ),
              ),
              const CremenBannerAd(),
            ],
          );
        },
      ),
    );
  }
}

class _ShopGridCard extends StatelessWidget {
  const _ShopGridCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final tier = context.select((CartCubit c) => c.state.tier);
    final defaultVariant =
        product.variants.isNotEmpty ? product.variants.first.label : null;
    final price =
        PricingCartUtils.resolveUnitPrice(product, defaultVariant, tier: tier);
    final compare =
        PricingCartUtils.resolveCompareAtPrice(product, defaultVariant);
    final discount = PricingCartUtils.discountPercent(price, compare);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductImage(
                    imageUrl: product.primaryImageUrl,
                    fallbackAssetPath: product.fallbackAssetPath,
                    borderRadius: 0,
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: VegBadge(isVeg: product.isVeg),
                  ),
                  if (discount != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$discount% OFF',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  if (defaultVariant != null)
                    Text(
                      defaultVariant,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        PricingCartUtils.formatInr(price),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.primary,
                        ),
                      ),
                      if (compare != null && compare > price) ...[
                        const SizedBox(width: 5),
                        Text(
                          PricingCartUtils.formatInr(compare),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textMuted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          context.read<CartCubit>().addProduct(
                                product,
                                variantLabel: defaultVariant,
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${product.name} added to cart'),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
