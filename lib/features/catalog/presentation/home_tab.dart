import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/models/product.dart';
import '../../../core/models/store_marketplace_link.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/pricing_gst_cart.dart';
import '../../../core/widgets/product_image.dart';
import '../../../core/widgets/shimmer_cards.dart';
import '../../cart/presentation/cart_cubit.dart';
import 'catalog_cubit.dart';
import 'product_detail_screen.dart';
import 'widgets/reels_strip.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.onExploreShop});

  final VoidCallback onExploreShop;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/cremenkart-app-logo.jpg',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CremenKart',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                Text(
                  'SURAT STREET FOOD & SNACKS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh menu',
            onPressed: () => context.read<CatalogCubit>().loadCatalog(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (context, state) {
          if (state.isLoading && state.products.isEmpty) {
            return const HomeMenuShimmer();
          }
          final snacksFirst = [
            ...state.products.where((p) => p.productType == ProductType.packaged),
            ...state.products.where((p) => p.productType != ProductType.packaged),
          ];
          final featured = snacksFirst.take(6).toList();
          final heroSnack = snacksFirst.cast<Product?>().firstWhere(
                (p) =>
                    p != null &&
                    p.productType == ProductType.packaged &&
                    p.primaryImageUrl != null,
                orElse: () => null,
              );
          return RefreshIndicator(
            onRefresh: () => context.read<CatalogCubit>().loadCatalog(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                _HeroBanner(
                  slogan: state.brand.slogan,
                  heroImageUrl: heroSnack?.primaryImageUrl,
                  onShopSnacks: () {
                    context
                        .read<CatalogCubit>()
                        .setCategory(ProductType.packaged);
                    onExploreShop();
                  },
                ),
                const SizedBox(height: 18),
                ReelsStrip(reels: state.reels),
                const SizedBox(height: 20),
                _CategoryShortcuts(onSelect: (type) {
                  context.read<CatalogCubit>().setCategory(type);
                  onExploreShop();
                }),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Surat Favourites',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    TextButton(
                      onPressed: onExploreShop,
                      child: const Text('View All →'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (featured.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Text(
                            'Menu is loading or offline.',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: () =>
                                context.read<CatalogCubit>().loadCatalog(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 248,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: featured.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, idx) =>
                          _FeaturedCard(product: featured[idx]),
                    ),
                  ),
                const SizedBox(height: 24),
                const Text(
                  'Also Available On',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                _MarketplaceStrip(
                  website: state.brand.website,
                  links: state.marketplaceLinks,
                ),
                ],
            ),
          );
        },
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.slogan,
    required this.onShopSnacks,
    this.heroImageUrl,
  });

  final String slogan;
  final String? heroImageUrl;
  final VoidCallback onShopSnacks;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1C1410), Color(0xFF7C2D12), Color(0xFFEA580C)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'PACKAGED SNACKS • SURAT SPECIAL',
                    style: TextStyle(
                      color: AppColors.accentGold,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Crunchy Surati Patra, Chakali & Namkeen',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Methi Sandwich Puri • Vatana • Chana\nFree shipping above ₹799',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: onShopSnacks,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.espresso,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                  ),
                  child: const Text('Shop Snacks →'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 98,
            height: 98,
            child: ProductImage(
              imageUrl: heroImageUrl,
              fallbackAssetPath: 'assets/images/cremenkart-app-logo.jpg',
              borderRadius: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryShortcuts extends StatelessWidget {
  const _CategoryShortcuts({required this.onSelect});

  final ValueChanged<ProductType?> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CatTile(
            title: 'Packaged\nSnacks',
            icon: Icons.inventory_2_rounded,
            color: AppColors.primary,
            onTap: () => onSelect(ProductType.packaged),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _CatTile(
            title: 'Fresh\nStreet Food',
            icon: Icons.ramen_dining_rounded,
            color: const Color(0xFF1C9AD9),
            onTap: () => onSelect(ProductType.freshFood),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _CatTile(
            title: 'Cremen\nMerch',
            icon: Icons.checkroom_rounded,
            color: AppColors.espresso,
            onTap: () => onSelect(ProductType.clothing),
          ),
        ),
      ],
    );
  }
}

class _MarketplaceStrip extends StatelessWidget {
  const _MarketplaceStrip({
    required this.website,
    required this.links,
  });

  final String website;
  final List<StoreMarketplaceLink> links;

  @override
  Widget build(BuildContext context) {
    final siteUrl =
        website.startsWith('http') ? website : 'https://$website';

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _MarketplaceTile(
          label: 'CremenKart',
          subtitle: website,
          assetPath: 'assets/images/cremenkart-app-logo.jpg',
          onTap: () => _openUrl(siteUrl),
        ),
        ...links.map(
          (link) => _MarketplaceTile(
            label: link.platform,
            logoUrl: link.logoUrl,
            onTap: () => _openUrl(link.url),
          ),
        ),
      ],
    );
  }

  Future<void> _openUrl(String raw) async {
    final uri = Uri.tryParse(raw);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _MarketplaceTile extends StatelessWidget {
  const _MarketplaceTile({
    required this.label,
    required this.onTap,
    this.subtitle,
    this.assetPath,
    this.logoUrl,
  });

  final String label;
  final String? subtitle;
  final String? assetPath;
  final String? logoUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.cardWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildIcon(),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.open_in_new_rounded,
              size: 14,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    if (assetPath != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset(assetPath!, width: 32, height: 32, fit: BoxFit.cover),
      );
    }
    if (logoUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: CachedNetworkImage(
          imageUrl: logoUrl!,
          width: 32,
          height: 32,
          fit: BoxFit.cover,
          errorWidget: (_, _, _) => _fallbackBadge(),
        ),
      );
    }
    return _fallbackBadge();
  }

  Widget _fallbackBadge() {
    final lower = label.trim().toLowerCase();
    Color bg = AppColors.primary;
    String mark = label.isNotEmpty ? label[0].toUpperCase() : 'M';
    if (lower.contains('meesho')) {
      bg = const Color(0xFF9F2089);
      mark = 'M';
    } else if (lower.contains('amazon')) {
      bg = const Color(0xFF131921);
      mark = 'a';
    } else if (lower.contains('flipkart')) {
      bg = const Color(0xFF2874F0);
      mark = 'F';
    } else if (lower.contains('instamart')) {
      bg = const Color(0xFFFC8019);
      mark = 'IM';
    }
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Text(
        mark,
        style: TextStyle(
          color: lower.contains('amazon')
              ? const Color(0xFFFF9900)
              : Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: mark.length > 1 ? 11 : 15,
        ),
      ),
    );
  }
}

class _CatTile extends StatelessWidget {
  const _CatTile({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.cardWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.border,
          ),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final tier = context.select((CartCubit c) => c.state.tier);
    final price = PricingCartUtils.resolveUnitPrice(product, null, tier: tier);

    return SizedBox(
      width: 172,
      child: Card(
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
              SizedBox(
                height: 124,
                width: double.infinity,
                child: ProductImage(
                  imageUrl: product.primaryImageUrl,
                  fallbackAssetPath: product.fallbackAssetPath,
                  borderRadius: 0,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        VegBadge(isVeg: product.isVeg),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.subtitle ?? product.productType.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          PricingCartUtils.formatInr(price),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: AppColors.primary,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            final variant = product.variants.isNotEmpty
                                ? product.variants.first.label
                                : null;
                            context
                                .read<CartCubit>()
                                .addProduct(product, variantLabel: variant);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${product.name} added to cart'),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              '+ Add',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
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
      ),
    );
  }
}
