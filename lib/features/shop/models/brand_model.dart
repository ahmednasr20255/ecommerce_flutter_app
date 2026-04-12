/// Model class for brand data in the e-commerce app
class BrandModel {
  final String id;
  final String name;
  final String logo;
  final String? description;
  final bool isVerified;
  final int productCount;

  const BrandModel({
    required this.id,
    required this.name,
    required this.logo,
    this.description,
    this.isVerified = true,
    required this.productCount,
  });

  /// Create a BrandModel from a Map (useful for API responses)
  factory BrandModel.fromMap(Map<String, dynamic> map) {
    return BrandModel(
      id: map['id'] as String,
      name: map['name'] as String,
      logo: map['logo'] as String,
      description: map['description'] as String?,
      isVerified: map['isVerified'] as bool? ?? true,
      productCount: map['productCount'] as int? ?? 0,
    );
  }

  /// Convert BrandModel to Map (useful for API requests)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'logo': logo,
      'description': description,
      'isVerified': isVerified,
      'productCount': productCount,
    };
  }

  /// Create a copy of BrandModel with updated fields
  BrandModel copyWith({
    String? id,
    String? name,
    String? logo,
    String? description,
    bool? isVerified,
    int? productCount,
  }) {
    return BrandModel(
      id: id ?? this.id,
      name: name ?? this.name,
      logo: logo ?? this.logo,
      description: description ?? this.description,
      isVerified: isVerified ?? this.isVerified,
      productCount: productCount ?? this.productCount,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BrandModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'BrandModel(id: $id, name: $name, productCount: $productCount)';
  }
}
