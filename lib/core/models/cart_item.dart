import 'package:equatable/equatable.dart';

class CartItem extends Equatable {
  const CartItem({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.requiresShipping,
    this.variantLabel,
    this.compareAtPrice,
    this.imageUrl,
    this.fallbackAssetPath,
  });

  final String productId;
  final String productName;
  final String? variantLabel;
  final double unitPrice;
  final double? compareAtPrice;
  final int quantity;
  final bool requiresShipping;
  final String? imageUrl;
  final String? fallbackAssetPath;

  String get lineKey => '$productId::${variantLabel ?? ''}';
  double get lineTotal => unitPrice * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      productId: productId,
      productName: productName,
      variantLabel: variantLabel,
      unitPrice: unitPrice,
      compareAtPrice: compareAtPrice,
      quantity: quantity ?? this.quantity,
      requiresShipping: requiresShipping,
      imageUrl: imageUrl,
      fallbackAssetPath: fallbackAssetPath,
    );
  }

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'productName': productName,
        'variantLabel': variantLabel,
        'unitPrice': unitPrice,
        'compareAtPrice': compareAtPrice,
        'quantity': quantity,
        'requiresShipping': requiresShipping,
        'imageUrl': imageUrl,
        'fallbackAssetPath': fallbackAssetPath,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: (json['productId'] as String?) ?? '',
      productName: (json['productName'] as String?) ?? '',
      variantLabel: json['variantLabel'] as String?,
      unitPrice: ((json['unitPrice'] as num?) ?? 0).toDouble(),
      compareAtPrice: (json['compareAtPrice'] as num?)?.toDouble(),
      quantity: (json['quantity'] as int?) ?? 1,
      requiresShipping: (json['requiresShipping'] as bool?) ?? true,
      imageUrl: json['imageUrl'] as String?,
      fallbackAssetPath: json['fallbackAssetPath'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        productId,
        productName,
        variantLabel,
        unitPrice,
        quantity,
        requiresShipping,
      ];
}
