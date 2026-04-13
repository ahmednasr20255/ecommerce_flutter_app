import 'package:cloud_firestore/cloud_firestore.dart';

/// Brand model for Firestore
class BrandModel {
  final String id;
  final String name;
  final String? description;
  final String logo;
  final String? website;
  final bool isVerified;
  final bool isActive;
  final int productCount;
  final DateTime createdAt;

  const BrandModel({
    required this.id,
    required this.name,
    this.description,
    required this.logo,
    this.website,
    this.isVerified = true,
    this.isActive = true,
    this.productCount = 0,
    required this.createdAt,
  });

  /// Create from Firestore document
  factory BrandModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BrandModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String?,
      logo: data['logo'] as String? ?? '',
      website: data['website'] as String?,
      isVerified: data['isVerified'] as bool? ?? true,
      isActive: data['isActive'] as bool? ?? true,
      productCount: data['productCount'] as int? ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'logo': logo,
      'website': website,
      'isVerified': isVerified,
      'isActive': isActive,
      'productCount': productCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Create copy with updated fields
  BrandModel copyWith({
    String? name,
    String? description,
    String? logo,
    String? website,
    bool? isVerified,
    bool? isActive,
    int? productCount,
  }) {
    return BrandModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      logo: logo ?? this.logo,
      website: website ?? this.website,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      productCount: productCount ?? this.productCount,
      createdAt: createdAt,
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
