/// Cart item model with product variations
class CartItemModel {
  final String id;
  final String productId;
  final String title;
  final String brand;
  final String image;
  final String size;
  final String color;
  final double unitPrice;
  final int quantity;
  final double totalPrice;
  final int stock;
  final DateTime addedAt;

  const CartItemModel({
    required this.id,
    required this.productId,
    required this.title,
    required this.brand,
    required this.image,
    required this.size,
    required this.color,
    required this.unitPrice,
    required this.quantity,
    required this.totalPrice,
    required this.stock,
    required this.addedAt,
  });

  /// Create from Map (for local storage)
  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      id: map['id'] as String,
      productId: map['productId'] as String,
      title: map['title'] as String,
      brand: map['brand'] as String,
      image: map['image'] as String,
      size: map['size'] as String,
      color: map['color'] as String,
      unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0.0,
      quantity: map['quantity'] as int? ?? 1,
      totalPrice: (map['totalPrice'] as num?)?.toDouble() ?? 0.0,
      stock: map['stock'] as int? ?? 0,
      addedAt: DateTime.parse(map['addedAt'] as String? ?? DateTime.now().toIso8601String()),
    );
  }

  /// Convert to Map (for local storage)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'title': title,
      'brand': brand,
      'image': image,
      'size': size,
      'color': color,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'stock': stock,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  /// Create copy with updated fields
  CartItemModel copyWith({
    String? productId,
    String? title,
    String? brand,
    String? image,
    String? size,
    String? color,
    double? unitPrice,
    int? quantity,
    double? totalPrice,
    int? stock,
  }) {
    return CartItemModel(
      id: id,
      productId: productId ?? this.productId,
      title: title ?? this.title,
      brand: brand ?? this.brand,
      image: image ?? this.image,
      size: size ?? this.size,
      color: color ?? this.color,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      totalPrice: totalPrice ?? this.totalPrice,
      stock: stock ?? this.stock,
      addedAt: addedAt,
    );
  }

  /// Update quantity and recalculate total price
  CartItemModel withUpdatedQuantity(int newQuantity) {
    return copyWith(
      quantity: newQuantity,
      totalPrice: unitPrice * newQuantity,
    );
  }

  /// Generate unique ID based on product ID, size, and color
  static String generateId(String productId, String size, String color) {
    return '$productId-$size-$color';
  }

  /// Check if item is in stock
  bool get isInStock => stock > 0;

  /// Check if quantity is valid (not exceeding stock)
  bool get isQuantityValid => quantity <= stock;

  /// Get available quantity that can be added
  int get availableQuantity => stock - quantity;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItemModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'CartItemModel(id: $id, title: $title, size: $size, color: $color, quantity: $quantity)';
  }
}
