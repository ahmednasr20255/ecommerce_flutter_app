import '../../../data/models/product_model.dart';

/// One cart row: **title**, **brand**, **unitPrice**, **quantity**, **image**, plus variant (**size**, **color**).
/// [lineTotal] is `unitPrice * quantity`.
class CartLineItem {
  const CartLineItem({
    required this.id,
    required this.image,
    required this.brand,
    required this.title,
    required this.size,
    required this.color,
    required this.unitPrice,
    required this.quantity,
  });

  final String id;
  final String image;
  final String brand;
  final String title;
  final String size;
  final String color;
  final double unitPrice;
  final int quantity;

  double get lineTotal => unitPrice * quantity;

  /// Create CartLineItem from ProductModel
  factory CartLineItem.fromProductModel(ProductModel product) {
    final variation = product.defaultVariation;
    return CartLineItem(
      id: '${product.id}_${variation.id}',
      image: product.images.isNotEmpty ? product.images.first : '',
      brand: product.brand,
      title: product.title,
      size: variation.size,
      color: variation.color,
      unitPrice: variation.price,
      quantity: 1,
    );
  }

  /// Create CartLineItem from product map (legacy support)
  factory CartLineItem.fromProductMap(Map<String, dynamic> product) {
    return CartLineItem(
      id: product['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      image: product['image'] as String? ?? '',
      brand: product['brand'] as String? ?? '',
      title: product['title'] as String? ?? '',
      size: product['size'] as String? ?? 'M',
      color: product['color'] as String? ?? 'Default',
      unitPrice: (product['price'] as num?)?.toDouble() ?? 0.0,
      quantity: 1,
    );
  }

  CartLineItem copyWith({
    String? id,
    String? image,
    String? brand,
    String? title,
    String? size,
    String? color,
    double? unitPrice,
    int? quantity,
  }) {
    return CartLineItem(
      id: id ?? this.id,
      image: image ?? this.image,
      brand: brand ?? this.brand,
      title: title ?? this.title,
      size: size ?? this.size,
      color: color ?? this.color,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
    );
  }
}
