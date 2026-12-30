import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/models/product.dart';
import '../../../core/services/ad_manager_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/pricing_gst_cart.dart';
import '../../../core/widgets/product_image.dart';
import '../../../core/widgets/tactile_stepper.dart';
import '../../cart/presentation/cart_cubit.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String? _selectedVariant;
  int _qty = 1;

  @override
  void initState() {
    super.initState();
    if (widget.product.variants.isNotEmpty) {
      _selectedVariant = widget.product.variants.first.label;
    }
    AdManagerService.instance.maybeShowInterstitial();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final tier = context.select((CartCubit c) => c.state.tier);
    final unitPrice =
        PricingCartUtils.resolveUnitPrice(p, _selectedVariant, tier: tier);
    final compareAt =
        PricingCartUtils.resolveCompareAtPrice(p, _selectedVariant);
    final discount = PricingCartUtils.discountPercent(unitPrice, compareAt);

    return Scaffold(
      appBar: AppBar(title: Text(p.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          AspectRatio(
            aspectRatio: 1.25,
            child: ProductImage(
              imageUrl: p.primaryImageUrl,
              fallbackAssetPath: p.fallbackAssetPath,
              borderRadius: 22,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              VegBadge(isVeg: p.isVeg),
              const SizedBox(width: 8),
              Chip(
                label: Text(p.productType.label),
                visualDensity: VisualDensity.compact,
              ),
              if (p.isSpicy) ...[
                const SizedBox(width: 8),
                const Chip(
                  label: Text('Spicy'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
              const Spacer(),
              if (p.ratingAvg != null)
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: AppColors.accentGold, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      '${p.ratingAvg!.toStringAsFixed(1)} (${p.ratingCount})',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            p.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          if (p.subtitle != null && p.subtitle!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              p.subtitle!,
              style: const TextStyle(
                fontSize: 14.5,
                color: AppColors.textMuted,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                PricingCartUtils.formatInr(unitPrice),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
              if (compareAt != null && compareAt > unitPrice) ...[
                const SizedBox(width: 10),
                Text(
                  PricingCartUtils.formatInr(compareAt),
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textMuted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
              if (discount != null) ...[
                const SizedBox(width: 10),
                Text(
                  '$discount% OFF',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.success,
                  ),
                ),
              ],
            ],
          ),
          if (p.variants.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text(
              'Select Option',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: p.variants.map((v) {
                final selected = _selectedVariant == v.label;
                return ChoiceChip(
                  label: Text(
                    '${v.label} • ${PricingCartUtils.formatInr(tier == PricingTier.wholesale ? (v.wholesalePrice ?? v.price) : v.price)}',
                  ),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedVariant = v.label),
                );
              }).toList(),
            ),
          ],
          if (p.description != null && p.description!.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text(
              'About this item',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              p.description!,
              style: const TextStyle(height: 1.5, fontSize: 14),
            ),
          ],
          if (p.ingredients != null && p.ingredients!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ingredients & Shelf Life',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(p.ingredients!, style: const TextStyle(fontSize: 13)),
                    if (p.bestBeforeLabel != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Best before: ${p.bestBeforeLabel}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          if (p.marketplaceLinks.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Also Available On',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: p.marketplaceLinks.map((link) {
                return ActionChip(
                  label: Text(link.platform),
                  onPressed: () async {
                    final uri = Uri.tryParse(link.url);
                    if (uri != null) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                );
              }).toList(),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.cardWhite,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              TactileStepper(
                value: _qty,
                min: 1,
                onChanged: (next) => setState(() => _qty = next),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    context.read<CartCubit>().addProduct(
                          p,
                          variantLabel: _selectedVariant,
                          quantity: _qty,
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${p.name} (×$_qty) added')),
                    );
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'Add • ${PricingCartUtils.formatInr(unitPrice * _qty)}',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
