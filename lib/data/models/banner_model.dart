import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Banner model for Firestore
class BannerModel {
  final String id;
  final String imageUrl;
  final bool isActive;
  final String targetScreen;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const BannerModel({
    required this.id,
    required this.imageUrl,
    required this.isActive,
    required this.targetScreen,
    required this.createdAt,
    this.updatedAt,
  });

  /// Create from Firestore document
  factory BannerModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Safe parsing with debug
    debugPrint("=== BannerModel.fromSnapshot DEBUG ===");
    debugPrint("Document ID: ${doc.id}");
    debugPrint("Raw data: $data");
    
    // Safe imageUrl parsing
    String imageUrl = '';
    try {
      final imageUrlRaw = data['imageUrl'];
      if (imageUrlRaw != null) {
        imageUrl = imageUrlRaw.toString();
      }
      debugPrint("Parsed imageUrl: '$imageUrl'");
    } catch (e) {
      debugPrint("Error parsing imageUrl: $e");
    }
    
    // Safe isActive parsing (supports multiple types)
    bool isActive = true; // Default to true
    try {
      final isActiveRaw = data['isActive'];
      if (isActiveRaw != null) {
        if (isActiveRaw is bool) {
          isActive = isActiveRaw;
        } else if (isActiveRaw is String) {
          final lower = isActiveRaw.toLowerCase().trim();
          isActive = lower == 'true' || lower == '1' || lower == 'yes';
        } else if (isActiveRaw is int) {
          isActive = isActiveRaw == 1;
        }
      }
      debugPrint("Parsed isActive: $isActive (from $isActiveRaw)");
    } catch (e) {
      debugPrint("Error parsing isActive: $e");
    }
    
    // Safe targetScreen parsing
    String targetScreen = '';
    try {
      final targetScreenRaw = data['targetScreen'];
      if (targetScreenRaw != null) {
        targetScreen = targetScreenRaw.toString();
      }
      debugPrint("Parsed targetScreen: '$targetScreen'");
    } catch (e) {
      debugPrint("Error parsing targetScreen: $e");
    }
    
    // Safe createdAt parsing
    DateTime createdAt = DateTime.now();
    try {
      final createdAtRaw = data['createdAt'];
      if (createdAtRaw is Timestamp) {
        createdAt = createdAtRaw.toDate();
      }
      debugPrint("Parsed createdAt: $createdAt");
    } catch (e) {
      debugPrint("Error parsing createdAt: $e");
    }
    
    // Safe updatedAt parsing
    DateTime? updatedAt;
    try {
      final updatedAtRaw = data['updatedAt'];
      if (updatedAtRaw is Timestamp) {
        updatedAt = updatedAtRaw.toDate();
      }
      debugPrint("Parsed updatedAt: $updatedAt");
    } catch (e) {
      debugPrint("Error parsing updatedAt: $e");
    }
    
    return BannerModel(
      id: doc.id,
      imageUrl: imageUrl,
      isActive: isActive,
      targetScreen: targetScreen,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toJson() {
    return {
      'imageUrl': imageUrl,
      'isActive': isActive,
      'targetScreen': targetScreen,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  /// Create copy with updated fields
  BannerModel copyWith({
    String? imageUrl,
    bool? isActive,
    String? targetScreen,
    DateTime? updatedAt,
  }) {
    return BannerModel(
      id: id,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      targetScreen: targetScreen ?? this.targetScreen,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BannerModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'BannerModel(id: $id, imageUrl: $imageUrl, isActive: $isActive, targetScreen: $targetScreen)';
  }
}
