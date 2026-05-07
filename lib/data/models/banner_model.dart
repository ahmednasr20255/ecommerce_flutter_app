import 'package:cloud_firestore/cloud_firestore.dart';

class BannerModel {
  final String id;
  final String imageUrl;
  final String? title;
  final String? targetScreen;
  final bool isActive;
  final DateTime createdAt;

  const BannerModel({
    required this.id,
    required this.imageUrl,
    this.title,
    this.targetScreen,
    this.isActive = true,
    required this.createdAt,
  });

  /// Firestore -> Model
  factory BannerModel.fromFirestore(
    Map<String, dynamic> data,
    String id,
  ) {
    return BannerModel(
      id: id,
      imageUrl: data['imageUrl'] ?? '',
      title: data['title'],
      targetScreen: data['targetScreen'],
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Model -> Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'imageUrl': imageUrl,
      'title': title,
      'targetScreen': targetScreen,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
