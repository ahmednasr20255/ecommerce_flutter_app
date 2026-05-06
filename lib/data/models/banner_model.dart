/// Model for promotional banners
class BannerModel {
  final String id;
  final String imageUrl;
  final String targetScreen;
  final bool active;

  BannerModel({
    required this.id,
    required this.imageUrl,
    required this.targetScreen,
    required this.active,
  });

  /// Create BannerModel from Firestore document
  factory BannerModel.fromFirestore(Map<String, dynamic> data, [String? id]) {
    return BannerModel(
      id: id ?? data['id'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      targetScreen: data['targetScreen'] as String? ?? '',
      active: data['active'] as bool? ?? false,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'imageUrl': imageUrl,
      'targetScreen': targetScreen,
      'active': active,
    };
  }

  @override
  String toString() {
    return 'BannerModel(id: $id, imageUrl: $imageUrl, targetScreen: $targetScreen, active: $active)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BannerModel &&
        other.id == id &&
        other.imageUrl == imageUrl &&
        other.targetScreen == targetScreen &&
        other.active == active;
  }

  @override
  int get hashCode => id.hashCode ^ imageUrl.hashCode ^ targetScreen.hashCode ^ active.hashCode;
}
