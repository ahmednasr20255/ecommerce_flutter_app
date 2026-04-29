import 'package:flutter/foundation.dart';
import '../models/banner_model.dart';
import 'firestore_repository.dart';

/// Repository for banner operations
class BannerRepository {
  final FirestoreRepository _firestoreRepo = FirestoreRepository();

  /// Get all active banners from Firestore
  Future<List<BannerModel>> getActiveBanners() async {
    try {
      debugPrint("=== FETCHING BANNERS DEBUG ===");
      debugPrint("Collection name: 'banners'");
      
      // Simple query without constraints first
      final querySnapshot = await _firestoreRepo.queryDocuments(
        collectionName: 'banners',
        constraints: [], // No constraints to debug raw data
      );

      debugPrint("Raw documents count: ${querySnapshot.docs.length}");
      
      // Debug raw data
      for (int i = 0; i < querySnapshot.docs.length; i++) {
        final doc = querySnapshot.docs[i];
        final data = doc.data() as Map<String, dynamic>;
        debugPrint("Document $i (ID: ${doc.id}):");
        debugPrint("  Raw data: $data");
        debugPrint("  imageUrl: ${data['imageUrl']} (${data['imageUrl'].runtimeType})");
        debugPrint("  isActive: ${data['isActive']} (${data['isActive'].runtimeType})");
        debugPrint("  targetScreen: ${data['targetScreen']} (${data['targetScreen'].runtimeType})");
        debugPrint("  createdAt: ${data['createdAt']} (${data['createdAt'].runtimeType})");
      }

      List<BannerModel> allBanners = [];
      List<String> parseErrors = [];

      // Safe parsing with error handling
      for (int i = 0; i < querySnapshot.docs.length; i++) {
        try {
          final banner = BannerModel.fromSnapshot(querySnapshot.docs[i]);
          allBanners.add(banner);
          debugPrint("Banner $i parsed successfully: ${banner.imageUrl}");
        } catch (e) {
          parseErrors.add("Document $i: $e");
          debugPrint("Error parsing banner $i: $e");
        }
      }

      debugPrint("Parsed banners count: ${allBanners.length}");
      if (parseErrors.isNotEmpty) {
        debugPrint("Parse errors: $parseErrors");
      }

      // Safe filtering for isActive (supports both boolean and string)
      List<BannerModel> activeBanners = [];
      for (int i = 0; i < allBanners.length; i++) {
        final banner = allBanners[i];
        final isActive = _isActiveValue(banner.isActive);
        debugPrint("Banner $i isActive check: ${banner.isActive} -> $isActive");
        if (isActive) {
          activeBanners.add(banner);
        }
      }

      debugPrint("=== BANNERS SUMMARY ===");
      debugPrint("Total documents: ${querySnapshot.docs.length}");
      debugPrint("Parsed banners: ${allBanners.length}");
      debugPrint("Active banners: ${activeBanners.length}");
      
      // Fallback: if no active banners, return all parsed banners
      if (activeBanners.isEmpty && allBanners.isNotEmpty) {
        debugPrint("FALLBACK: No active banners found, returning all parsed banners");
        return allBanners;
      }
      
      return activeBanners;
    } catch (e) {
      debugPrint("=== CRITICAL ERROR IN BANNER FETCH ===");
      debugPrint("Error: $e");
      debugPrint("Stack trace: ${StackTrace.current}");
      rethrow;
    }
  }

  /// Safe isActive value checker (supports boolean and string)
  bool _isActiveValue(dynamic isActive) {
    if (isActive == null) return false;
    if (isActive is bool) return isActive;
    if (isActive is String) {
      final lower = isActive.toLowerCase().trim();
      return lower == 'true' || lower == '1' || lower == 'yes';
    }
    if (isActive is int) return isActive == 1;
    return false;
  }

  /// Get all banners (including inactive ones)
  Future<List<BannerModel>> getAllBanners() async {
    try {
      final querySnapshot = await _firestoreRepo.queryDocuments(
        collectionName: 'banners',
        constraints: [
          OrderByConstraint('createdAt', descending: true),
        ],
      );

      final banners = querySnapshot.docs
          .map((doc) => BannerModel.fromSnapshot(doc))
          .toList();

      return banners;
    } catch (e) {
      debugPrint("Error fetching all banners: $e");
      rethrow;
    }
  }

  /// Get banner by ID
  Future<BannerModel?> getBannerById(String bannerId) async {
    try {
      final doc = await _firestoreRepo.getDocumentById(
        collectionName: 'banners',
        documentId: bannerId,
      );

      if (!doc.exists) return null;
      return BannerModel.fromSnapshot(doc);
    } catch (e) {
      debugPrint("Error fetching banner by ID: $e");
      rethrow;
    }
  }

  /// Create banner
  Future<void> createBanner(BannerModel banner) async {
    try {
      await _firestoreRepo.addDocument(
        collectionName: 'banners',
        data: banner.toJson(),
      );
      debugPrint("Banner created successfully: ${banner.id}");
    } catch (e) {
      debugPrint("Error creating banner: $e");
      rethrow;
    }
  }

  /// Update banner
  Future<void> updateBanner(BannerModel banner) async {
    try {
      await _firestoreRepo.updateDocument(
        collectionName: 'banners',
        documentId: banner.id,
        data: banner.toJson(),
      );
      debugPrint("Banner updated successfully: ${banner.id}");
    } catch (e) {
      debugPrint("Error updating banner: $e");
      rethrow;
    }
  }

  /// Delete banner
  Future<void> deleteBanner(String bannerId) async {
    try {
      await _firestoreRepo.deleteDocument(
        collectionName: 'banners',
        documentId: bannerId,
      );
      debugPrint("Banner deleted successfully: $bannerId");
    } catch (e) {
      debugPrint("Error deleting banner: $e");
      rethrow;
    }
  }

  /// Toggle banner active status
  Future<void> toggleBannerStatus(String bannerId, bool isActive) async {
    try {
      final banner = await getBannerById(bannerId);
      if (banner == null) throw Exception('Banner not found');

      final updatedBanner = banner.copyWith(
        isActive: isActive,
        updatedAt: DateTime.now(),
      );

      await updateBanner(updatedBanner);
      debugPrint("Banner status toggled: $bannerId -> active: $isActive");
    } catch (e) {
      debugPrint("Error toggling banner status: $e");
      rethrow;
    }
  }

  /// Stream active banners (real-time updates)
  Stream<List<BannerModel>> streamActiveBanners() {
    return _firestoreRepo
        .streamDocuments(
          collectionName: 'banners',
          constraints: [
            OrderByConstraint('createdAt', descending: true),
          ],
        )
        .map((snapshot) {
          final allBanners = snapshot.docs
              .map((doc) => BannerModel.fromSnapshot(doc))
              .toList();
          
          // Filter only active banners on client side
          final activeBanners = allBanners.where((banner) => banner.isActive).toList();
          
          debugPrint("Active banners stream updated: ${activeBanners.length}");
          return activeBanners;
        });
  }

  /// Stream all banners (real-time updates)
  Stream<List<BannerModel>> streamAllBanners() {
    return _firestoreRepo
        .streamDocuments(
          collectionName: 'banners',
          constraints: [
            OrderByConstraint('createdAt', descending: true),
          ],
        )
        .map((snapshot) {
          final banners = snapshot.docs
              .map((doc) => BannerModel.fromSnapshot(doc))
              .toList();
          
          debugPrint("All banners stream updated: ${banners.length}");
          return banners;
        });
  }
}
