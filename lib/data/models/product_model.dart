import 'package:cloud_firestore/cloud_firestore.dart';

/// Product variation model
class ProductVariation {
  final String id;
  final String size;
  final String color;
  final double price;
  final int stock;
  final String? image;

  const ProductVariation({
    required this.id,
    required this.size,
    required this.color,
    required this.price,
    required this.stock,
    this.image,
  });

  /// Create from Firestore document
  factory ProductVariation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProductVariation(
      id: doc.id,
      size: data['size'] as String? ?? '',
      color: data['color'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      stock: data['stock'] as int? ?? 0,
      image: data['image'] as String?,
    );
  }

  /// Create from Map
  factory ProductVariation.fromMap(Map<String, dynamic> data) {
    return ProductVariation(
      id: data['id'] as String? ?? '',
      size: data['size'] as String? ?? '',
      color: data['color'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      stock: data['stock'] as int? ?? 0,
      image: data['image'] as String?,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'size': size,
      'color': color,
      'price': price,
      'stock': stock,
      'image': image,
    };
  }

  /// Check if variation is in stock
  bool get isInStock => stock > 0;
}

/// Product model for Firestore
class ProductModel {
  final String id;
  final String title;
  final String description;
  final String brand;
  final String categoryId;
  final List<String> images;
  final List<ProductVariation> variations;
  final List<String> tags;
  final double rating;
  final int reviewCount;
  final bool isActive;
  final bool isFeatured;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.brand,
    required this.categoryId,
    required this.images,
    required this.variations,
    this.tags = const [],
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isActive = true,
    this.isFeatured = false,
    required this.createdAt,
    this.updatedAt,
  });

  /// Create from Firestore document
  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Parse variations
    final variationsData = data['variations'] as List? ?? [];
    final variations = variationsData
        .map((v) => ProductVariation.fromMap(v as Map<String, dynamic>))
        .toList();

    return ProductModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      brand: data['brand'] as String? ?? '',
      categoryId: data['categoryId'] as String? ?? '',
      images: List<String>.from(data['images'] as List? ?? []),
      variations: variations,
      tags: List<String>.from(data['tags'] as List? ?? []),
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: data['reviewCount'] as int? ?? 0,
      isActive: data['isActive'] as bool? ?? true,
      isFeatured: data['isFeatured'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'brand': brand,
      'categoryId': categoryId,
      'images': images,
      'variations': variations.map((v) => v.toFirestore()).toList(),
      'tags': tags,
      'rating': rating,
      'reviewCount': reviewCount,
      'isActive': isActive,
      'isFeatured': isFeatured,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : FieldValue.delete(),
    };
  }

  /// Get default variation (first variation)
  ProductVariation get defaultVariation => variations.isNotEmpty ? variations.first : 
    const ProductVariation(id: '', size: 'M', color: 'Black', price: 0.0, stock: 0);

  /// Get minimum price from variations
  double get minPrice {
    if (variations.isEmpty) return 0.0;
    return variations.map((v) => v.price).reduce((a, b) => a < b ? a : b);
  }

  /// Get maximum price from variations
  double get maxPrice {
    if (variations.isEmpty) return 0.0;
    return variations.map((v) => v.price).reduce((a, b) => a > b ? a : b);
  }

  /// Check if any variation is in stock
  bool get isInStock => variations.any((v) => v.isInStock);

  /// Get available sizes
  List<String> get availableSizes {
    return variations.map((v) => v.size).toSet().toList();
  }

  /// Get available colors
  List<String> get availableColors {
    return variations.map((v) => v.color).toSet().toList();
  }

  /// Convert to map for compatibility with existing UI components
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'brand': brand,
      'price': defaultVariation.price,
      'image': images.isNotEmpty ? images.first : '',
      'size': defaultVariation.size,
      'color': defaultVariation.color,
      'categoryId': categoryId,
      'description': description,
      'rating': rating,
      'reviewCount': reviewCount,
      'isActive': isActive,
      'isFeatured': isFeatured,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Create copy with updated fields
  ProductModel copyWith({
    String? title,
    String? description,
    String? brand,
    String? categoryId,
    List<String>? images,
    List<ProductVariation>? variations,
    List<String>? tags,
    double? rating,
    int? reviewCount,
    bool? isActive,
    bool? isFeatured,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      brand: brand ?? this.brand,
      categoryId: categoryId ?? this.categoryId,
      images: images ?? this.images,
      variations: variations ?? this.variations,
      tags: tags ?? this.tags,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ProductModel(id: $id, title: $title, brand: $brand)';
  }
}
