import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dummy_data_seeder.dart';
import '../repositories/firestore_repository.dart';

/// One-time data seeder that runs only on first app launch
/// 
/// This service ensures complete dataset is seeded exactly once:
/// 1. Checks local flag "products_seeded"
/// 2. If not seeded: clears existing products and uploads fresh dataset (products, categories, brands)
/// 3. Sets flag to true to prevent re-seeding
/// 4. On subsequent runs: does nothing, app reads from Firestore normally
class OneTimeProductSeeder {
  static const String _productsSeededKey = 'products_seeded';
  
  /// Check if products have been seeded
  static Future<bool> _isProductsSeeded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_productsSeededKey) ?? false;
    } catch (e) {
      debugPrint('Error checking seeding status: $e');
      return false; // Assume not seeded if there's an error
    }
  }

  /// Mark products as seeded
  static Future<void> _markAsSeeded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_productsSeededKey, true);
      debugPrint('Products seeding marked as complete');
    } catch (e) {
      debugPrint('Error marking seeding status: $e');
    }
  }

  /// Clear all products from Firestore collection
  static Future<void> _clearProductsCollection() async {
    try {
      debugPrint('=== CLEARING PRODUCTS COLLECTION ===');
      
      final firestoreRepo = FirestoreRepository();
      final querySnapshot = await firestoreRepo.queryDocuments(
        collectionName: 'products',
      );

      debugPrint('Found ${querySnapshot.docs.length} products to delete');

      // Delete all documents
      for (final doc in querySnapshot.docs) {
        await firestoreRepo.deleteDocument(
          collectionName: 'products',
          documentId: doc.id,
        );
      }

      debugPrint('Products collection cleared successfully');
    } catch (e) {
      debugPrint('Error clearing products collection: $e');
      rethrow;
    }
  }

  /// Run one-time seeding process
  static Future<void> runOneTimeSeeding() async {
    try {
      debugPrint('=== ONE-TIME PRODUCT SEEDING START ===');
      
      // Check if already seeded
      final isSeeded = await _isProductsSeeded();
      if (isSeeded) {
        debugPrint('Products already seeded. Skipping seeding process.');
        return;
      }

      debugPrint('Products not seeded yet. Starting seeding process...');

      // Ensure Firebase is initialized
      if (Firebase.apps.isEmpty) {
        throw Exception('Firebase not initialized. Cannot seed products.');
      }

      // Clear existing products
      await _clearProductsCollection();

      // Seed fresh products, categories, and brands
      debugPrint('Uploading fresh products, categories, and brands...');
      await DummyDataSeeder.seedAllData();

      // Mark as seeded
      await _markAsSeeded();

      debugPrint('=== ONE-TIME PRODUCT SEEDING COMPLETE ===');
    } catch (e) {
      debugPrint('Error in one-time seeding: $e');
      rethrow;
    }
  }

  /// Force re-seeding (for development/testing only)
  /// This will clear the flag and re-seed products
  static Future<void> forceReseed() async {
    try {
      debugPrint('=== FORCE RE-SEEDING START ===');
      
      // Clear the flag
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_productsSeededKey);
      debugPrint('Seeding flag cleared');

      // Run seeding again
      await runOneTimeSeeding();
      
      debugPrint('=== FORCE RE-SEEDING COMPLETE ===');
    } catch (e) {
      debugPrint('Error in force re-seeding: $e');
      rethrow;
    }
  }

  /// Get seeding status for debugging
  static Future<Map<String, dynamic>> getSeedingStatus() async {
    try {
      final isSeeded = await _isProductsSeeded();
      final firestoreRepo = FirestoreRepository();
      final querySnapshot = await firestoreRepo.queryDocuments(
        collectionName: 'products',
      );

      return {
        'isSeeded': isSeeded,
        'productsCount': querySnapshot.docs.length,
        'flagKey': _productsSeededKey,
      };
    } catch (e) {
      debugPrint('Error getting seeding status: $e');
      return {
        'isSeeded': false,
        'productsCount': 0,
        'flagKey': _productsSeededKey,
        'error': e.toString(),
      };
    }
  }

  /// Reset seeding flag (for development/testing only)
  static Future<void> resetSeedingFlag() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_productsSeededKey);
      debugPrint('Seeding flag reset. Next app run will re-seed products.');
    } catch (e) {
      debugPrint('Error resetting seeding flag: $e');
    }
  }
}
