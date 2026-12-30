import 'package:equatable/equatable.dart';
import '../config/app_config.dart';

enum ProductType {
  packaged,
  freshFood,
  clothing;

  static ProductType fromString(String? raw) {
    switch (raw) {
      case 'fresh_food':
        return ProductType.freshFood;
      case 'clothing':
        return ProductType.clothing;
      case 'packaged':
      default:
        return ProductType.packaged;
    }
  }

  String get label {
    switch (this) {
      case ProductType.packaged:
        return 'Packaged Snacks';
      case ProductType.freshFood:
        return 'Fresh Street Food';
      case ProductType.clothing:
        return 'Cremen Merch';
    }
  }
}

class ProductVariant extends Equatable {
  const ProductVariant({
    required this.label,
    required this.price,
    this.compareAtPrice,
    this.wholesalePrice,
  });

  final String label;
  final double price;
  final double? compareAtPrice;
  final double? wholesalePrice;

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      label: (json['label'] as String?) ?? '',
      price: ((json['price'] as num?) ?? 0).toDouble(),
      compareAtPrice: (json['compareAtPrice'] as num?)?.toDouble(),
      wholesalePrice: (json['wholesalePrice'] as num?)?.toDouble(),
    );
  }

  @override
  List<Object?> get props => [label, price, compareAtPrice, wholesalePrice];
}

class ProductMedia extends Equatable {
  const ProductMedia({
    required this.id,
    required this.kind,
    required this.storagePath,
    this.isPrimary = false,
    this.sortOrder = 0,
    this.altText,
  });

  final String id;
  final String kind;
  final String storagePath;
  final bool isPrimary;
  final int sortOrder;
  final String? altText;

  String get publicUrl {
    if (storagePath.startsWith('http://') || storagePath.startsWith('https://')) {
      return storagePath;
    }
    final clean = storagePath.replaceFirst(RegExp(r'^/+'), '');
    return '${AppConfig.supabaseUrl}/storage/v1/object/public/cremen-media/$clean';
  }

  factory ProductMedia.fromJson(Map<String, dynamic> json) {
    return ProductMedia(
      id: (json['id'] as String?) ?? '',
      kind: (json['kind'] as String?) ?? 'image',
      storagePath: (json['storage_path'] as String?) ?? '',
      isPrimary: (json['is_primary'] as bool?) ?? false,
      sortOrder: (json['sort_order'] as int?) ?? 0,
      altText: json['alt_text'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, kind, storagePath, isPrimary, sortOrder];
}

class MarketplaceLink extends Equatable {
  const MarketplaceLink({
    required this.platform,
    required this.url,
  });

  final String platform;
  final String url;

  factory MarketplaceLink.fromJson(Map<String, dynamic> json) {
    return MarketplaceLink(
      platform: (json['platform'] as String?) ?? '',
      url: (json['url'] as String?) ?? '',
    );
  }

  @override
  List<Object?> get props => [platform, url];
}

class Product extends Equatable {
  const Product({
    required this.id,
    required this.productType,
    required this.slug,
    required this.name,
    required this.basePrice,
    this.subtitle,
    this.description,
    this.compareAtPrice,
    this.wholesalePrice,
    this.variants = const [],
    this.requiresShipping = true,
    this.isVeg = true,
    this.isSpicy = false,
    this.prepTimeLabel,
    this.weightLabel,
    this.ingredients,
    this.bestBeforeLabel,
    this.ratingAvg,
    this.ratingCount = 0,
    this.likeCount = 0,
    this.sortOrder = 0,
    this.media = const [],
    this.marketplaceLinks = const [],
    this.clothingDetails,
  });

  final String id;
  final ProductType productType;
  final String slug;
  final String name;
  final String? subtitle;
  final String? description;
  final double basePrice;
  final double? compareAtPrice;
  final double? wholesalePrice;
  final List<ProductVariant> variants;
  final bool requiresShipping;
  final bool isVeg;
  final bool isSpicy;
  final String? prepTimeLabel;
  final String? weightLabel;
  final String? ingredients;
  final String? bestBeforeLabel;
  final double? ratingAvg;
  final int ratingCount;
  final int likeCount;
  final int sortOrder;
  final List<ProductMedia> media;
  final List<MarketplaceLink> marketplaceLinks;
  final Map<String, dynamic>? clothingDetails;

  String? get primaryImageUrl {
    final images = media.where((m) => m.kind == 'image').toList();
    if (images.isEmpty) return null;
    final primary = images.where((m) => m.isPrimary).toList();
    return (primary.isNotEmpty ? primary.first : images.first).publicUrl;
  }

  /// Local fallback asset for signature Surat street foods when remote media is absent.
  String? get fallbackAssetPath {
    final s = slug.toLowerCase();
    if (s.contains('aalu') || s.contains('aloo')) {
      return 'assets/images/foods/aalu_puri.png';
    }
    if (s.contains('chinese')) return 'assets/images/foods/chinese_bhel.png';
    if (s.contains('collegian')) return 'assets/images/foods/collegian_bhel.png';
    if (s.contains('bhel')) return 'assets/images/foods/bhel_puri.png';
    if (s.contains('dahi')) return 'assets/images/foods/dahi_puri.png';
    if (s.contains('papadi') || s.contains('papdi')) {
      return 'assets/images/foods/papadi_chaat.png';
    }
    if (s.contains('khaman')) return 'assets/images/foods/rasawala_khaman.png';
    return null;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawVariants = (json['variants'] as List<dynamic>?) ?? const [];
    final rawMedia = (json['product_media'] as List<dynamic>?) ?? const [];
    final rawLinks = (json['marketplace_links'] as List<dynamic>?) ?? const [];

    final parsedMedia = rawMedia
        .whereType<Map<String, dynamic>>()
        .map(ProductMedia.fromJson)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return Product(
      id: (json['id'] as String?) ?? '',
      productType: ProductType.fromString(json['product_type'] as String?),
      slug: (json['slug'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      subtitle: json['subtitle'] as String?,
      description: json['description'] as String?,
      basePrice: ((json['base_price'] as num?) ?? 0).toDouble(),
      compareAtPrice: (json['compare_at_price'] as num?)?.toDouble(),
      wholesalePrice: (json['wholesale_price'] as num?)?.toDouble(),
      variants: rawVariants
          .whereType<Map<String, dynamic>>()
          .map(ProductVariant.fromJson)
          .toList(),
      requiresShipping: (json['requires_shipping'] as bool?) ?? true,
      isVeg: (json['is_veg'] as bool?) ?? true,
      isSpicy: (json['is_spicy'] as bool?) ?? false,
      prepTimeLabel: json['prep_time_label'] as String?,
      weightLabel: json['weight_label'] as String?,
      ingredients: json['ingredients'] as String?,
      bestBeforeLabel: json['best_before_label'] as String?,
      ratingAvg: (json['rating_avg'] as num?)?.toDouble(),
      ratingCount: (json['rating_count'] as int?) ?? 0,
      likeCount: (json['like_count'] as int?) ?? 0,
      sortOrder: (json['sort_order'] as int?) ?? 0,
      media: parsedMedia,
      marketplaceLinks: rawLinks
          .whereType<Map<String, dynamic>>()
          .map(MarketplaceLink.fromJson)
          .where((l) => l.platform.isNotEmpty && l.url.isNotEmpty)
          .toList(),
      clothingDetails: json['clothing_details'] is Map<String, dynamic>
          ? json['clothing_details'] as Map<String, dynamic>
          : null,
    );
  }

  @override
  List<Object?> get props => [id, slug, name, basePrice, sortOrder];
}
