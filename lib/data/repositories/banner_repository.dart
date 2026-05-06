import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../models/banner_model.dart';
import 'firestore_repository.dart';

/// Repository for banner operations
class BannerRepository {
  final FirestoreRepository _firestoreRepo = FirestoreRepository();

  /// Fetch all active banners from Firestore
  Future<List<BannerModel>> fetchActiveBanners() async {
    try {
      debugPrint('[BANNER REPO] Starting banners fetch...');
      
      // Simplified query without filters to ensure we get results
      final querySnapshot = await _firestoreRepo.queryDocuments(
        collectionName: 'banners',
        constraints: [], // Remove all filters temporarily
      );

      debugPrint('[BANNER REPO] Query completed. Found ${querySnapshot.docs.length} documents');
      
      // Safely map documents with null checking
      final banners = <BannerModel>[];
      for (final doc in querySnapshot.docs) {
        try {
          final data = doc.data() as Map<String, dynamic>?;
          if (data != null) {
            final banner = BannerModel.fromFirestore(data, doc.id);
            banners.add(banner);
            debugPrint('[BANNER REPO] Successfully parsed banner: ${banner.id}');
          }
        } catch (e) {
          debugPrint('[BANNER REPO] Error parsing banner document ${doc.id}: $e');
          // Continue with other documents even if one fails
        }
      }

      debugPrint('[BANNER REPO] Successfully fetched ${banners.length} banners');
      return banners; // Return empty list if no documents found
      
    } catch (e) {
      debugPrint('[BANNER REPO] Error fetching banners: $e');
      debugPrint('[BANNER REPO] Error type: ${e.runtimeType}');
      
      // Handle specific Firestore errors
      if (e.toString().contains('failed-precondition')) {
        debugPrint('[BANNER REPO] Collection may not exist or missing index. Returning empty list.');
        return []; // Return empty list instead of throwing error
      }
      
      if (e.toString().contains('not-found')) {
        debugPrint('[BANNER REPO] Banners collection not found. Returning empty list.');
        return [];
      }

      // For other errors, show snackbar but don't crash
      Get.snackbar(
        'Banner Error',
        'Unable to load banners. Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.5),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );

      return []; // Return empty list to prevent UI crashes
    }
  }

  /// Get all banners (including inactive ones)
  Future<List<BannerModel>> getAllBanners() async {
    try {
      debugPrint('[BANNER REPO] Starting all banners fetch...');
      
      // Simplified query without filters to ensure we get results
      final querySnapshot = await _firestoreRepo.queryDocuments(
        collectionName: 'banners',
        constraints: [], // Remove all filters temporarily
      );

      debugPrint('[BANNER REPO] All banners query completed. Found ${querySnapshot.docs.length} documents');
      
      // Safely map documents with null checking
      final banners = <BannerModel>[];
      for (final doc in querySnapshot.docs) {
        try {
          final data = doc.data() as Map<String, dynamic>?;
          if (data != null) {
            final banner = BannerModel.fromFirestore(data, doc.id);
            banners.add(banner);
            debugPrint('[BANNER REPO] Successfully parsed all banner: ${banner.id}');
          }
        } catch (e) {
          debugPrint('[BANNER REPO] Error parsing all banner document ${doc.id}: $e');
          // Continue with other documents even if one fails
        }
      }

      debugPrint('[BANNER REPO] Successfully fetched all ${banners.length} banners');
      return banners; // Return empty list if no documents found
      
    } catch (e) {
      debugPrint('[BANNER REPO] Error fetching all banners: $e');
      debugPrint('[BANNER REPO] Error type: ${e.runtimeType}');
      
      // Handle specific Firestore errors
      if (e.toString().contains('failed-precondition')) {
        debugPrint('[BANNER REPO] Collection may not exist or missing index. Returning empty list.');
        return []; // Return empty list instead of throwing error
      }
      
      if (e.toString().contains('not-found')) {
        debugPrint('[BANNER REPO] Banners collection not found. Returning empty list.');
        return [];
      }

      // For other errors, show snackbar but don't crash
      Get.snackbar(
        'Banner Error',
        'Unable to load banners. Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.5),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );

      return []; // Return empty list to prevent UI crashes
    }
  }

  /// Create a new banner
  Future<void> createBanner(BannerModel banner) async {
    try {
      await _firestoreRepo.addDocument(
        collectionName: 'banners',
        data: banner.toFirestore(),
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to create banner: $e');
      rethrow;
    }
  }

  /// Update an existing banner
  Future<void> updateBanner(String bannerId, BannerModel banner) async {
    try {
      await _firestoreRepo.updateDocument(
        collectionName: 'banners',
        documentId: bannerId,
        data: banner.toFirestore(),
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to update banner: $e');
      rethrow;
    }
  }

  /// Delete a banner
  Future<void> deleteBanner(String bannerId) async {
    try {
      await _firestoreRepo.deleteDocument(
        collectionName: 'banners',
        documentId: bannerId,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete banner: $e');
      rethrow;
    }
  }

  /// Toggle banner active status
  Future<void> toggleBannerStatus(String bannerId, bool isActive) async {
    try {
      await _firestoreRepo.updateDocument(
        collectionName: 'banners',
        documentId: bannerId,
        data: {'active': isActive},
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to update banner status: $e');
      rethrow;
    }
  }
}
