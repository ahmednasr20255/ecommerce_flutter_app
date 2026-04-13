import 'package:get/get.dart';

import '../models/brand_model.dart';
import 'firestore_repository.dart';

/// Repository for brand operations
class BrandRepository {
  final FirestoreRepository _firestoreRepo = FirestoreRepository();
  final RxList<BrandModel> _cachedBrands = <BrandModel>[].obs;
  final RxBool _isBrandsLoaded = false.obs;

  /// Get cached brands
  List<BrandModel> get cachedBrands => _cachedBrands;

  /// Check if brands are loaded
  bool get isBrandsLoaded => _isBrandsLoaded.value;

  /// Get all brands (with caching)
  Future<List<BrandModel>> getAllBrands({bool forceRefresh = false}) async {
    if (!forceRefresh && _isBrandsLoaded.value) {
      return _cachedBrands;
    }

    try {
      final querySnapshot = await _firestoreRepo.queryDocuments(
        collectionName: 'brands',
        constraints: [
          OrderByConstraint('name', descending: false),
        ],
      );

      final brands = querySnapshot.docs
          .map((doc) => BrandModel.fromFirestore(doc))
          .where((brand) => brand.isActive)
          .toList();

      _cachedBrands.assignAll(brands);
      _isBrandsLoaded.value = true;
      
      return brands;
    } catch (e) {
      rethrow;
    }
  }

  /// Get brand by ID
  Future<BrandModel?> getBrandById(String brandId) async {
    try {
      // Check cache first
      final cachedBrand = _cachedBrands.firstWhereOrNull(
        (brand) => brand.id == brandId,
      );
      if (cachedBrand != null) return cachedBrand;

      // Fetch from Firestore
      final doc = await _firestoreRepo.getDocumentById(
        collectionName: 'brands',
        documentId: brandId,
      );

      if (!doc.exists) return null;
      return BrandModel.fromFirestore(doc);
    } catch (e) {
      rethrow;
    }
  }

  /// Get brand by name
  Future<BrandModel?> getBrandByName(String brandName) async {
    try {
      // Check cache first
      final cachedBrand = _cachedBrands.firstWhereOrNull(
        (brand) => brand.name.toLowerCase() == brandName.toLowerCase(),
      );
      if (cachedBrand != null) return cachedBrand;

      // Query from Firestore
      final querySnapshot = await _firestoreRepo.queryDocuments(
        collectionName: 'brands',
        constraints: [
          WhereConstraint('name', '==', brandName),
        ],
        limit: 1,
      );

      if (querySnapshot.docs.isEmpty) return null;
      return BrandModel.fromFirestore(querySnapshot.docs.first);
    } catch (e) {
      rethrow;
    }
  }

  /// Create brand
  Future<void> createBrand(BrandModel brand) async {
    try {
      await _firestoreRepo.addDocument(
        collectionName: 'brands',
        data: brand.toFirestore(),
      );
      
      // Refresh cache
      await getAllBrands(forceRefresh: true);
    } catch (e) {
      rethrow;
    }
  }

  /// Update brand
  Future<void> updateBrand(BrandModel brand) async {
    try {
      await _firestoreRepo.updateDocument(
        collectionName: 'brands',
        documentId: brand.id,
        data: brand.toFirestore(),
      );
      
      // Update cache
      final index = _cachedBrands.indexWhere((brand) => brand.id == brand.id);
      if (index != -1) {
        _cachedBrands[index] = brand;
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Delete brand
  Future<void> deleteBrand(String brandId) async {
    try {
      await _firestoreRepo.deleteDocument(
        collectionName: 'brands',
        documentId: brandId,
      );
      
      // Remove from cache
      _cachedBrands.removeWhere((brand) => brand.id == brandId);
    } catch (e) {
      rethrow;
    }
  }

  /// Toggle brand active status
  Future<void> toggleBrandStatus(String brandId) async {
    try {
      final brand = await getBrandById(brandId);
      if (brand == null) throw Exception('Brand not found');

      final updatedBrand = brand.copyWith(isActive: !brand.isActive);
      await updateBrand(updatedBrand);
    } catch (e) {
      rethrow;
    }
  }

  /// Update brand product count
  Future<void> updateBrandProductCount(String brandId, int count) async {
    try {
      await _firestoreRepo.updateDocument(
        collectionName: 'brands',
        documentId: brandId,
        data: {'productCount': count},
      );
      
      // Update cache
      final index = _cachedBrands.indexWhere((brand) => brand.id == brandId);
      if (index != -1) {
        _cachedBrands[index] = _cachedBrands[index].copyWith(productCount: count);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Increment brand product count
  Future<void> incrementBrandProductCount(String brandId, {int increment = 1}) async {
    try {
      final brand = await getBrandById(brandId);
      if (brand == null) throw Exception('Brand not found');

      final newCount = brand.productCount + increment;
      await updateBrandProductCount(brandId, newCount);
    } catch (e) {
      rethrow;
    }
  }

  /// Decrement brand product count
  Future<void> decrementBrandProductCount(String brandId, {int decrement = 1}) async {
    try {
      final brand = await getBrandById(brandId);
      if (brand == null) throw Exception('Brand not found');

      final newCount = (brand.productCount - decrement).clamp(0, double.infinity).toInt();
      await updateBrandProductCount(brandId, newCount);
    } catch (e) {
      rethrow;
    }
  }

  /// Get brands by category (based on products)
  Future<List<BrandModel>> getBrandsByCategory(String categoryId) async {
    try {
      // This would typically involve a more complex query or join
      // For now, we'll return all active brands
      return await getAllBrands();
    } catch (e) {
      rethrow;
    }
  }

  /// Search brands by name
  Future<List<BrandModel>> searchBrands(String query) async {
    try {
      if (query.isEmpty) {
        return await getAllBrands();
      }

      final lowercaseQuery = query.toLowerCase();
      
      // Search in cache first
      final cachedResults = _cachedBrands.where((brand) {
        return brand.name.toLowerCase().contains(lowercaseQuery) ||
               (brand.description?.toLowerCase().contains(lowercaseQuery) ?? false);
      }).toList();

      if (cachedResults.isNotEmpty) {
        return cachedResults;
      }

      // Search in Firestore
      final querySnapshot = await _firestoreRepo.queryDocuments(
        collectionName: 'brands',
        constraints: [
          OrderByConstraint('name', descending: false),
        ],
      );

      return querySnapshot.docs
          .map((doc) => BrandModel.fromFirestore(doc))
          .where((brand) => brand.isActive &&
              (brand.name.toLowerCase().contains(lowercaseQuery) ||
               (brand.description?.toLowerCase().contains(lowercaseQuery) ?? false)))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Stream brands
  Stream<List<BrandModel>> streamBrands() {
    return _firestoreRepo
        .streamDocuments(
          collectionName: 'brands',
          constraints: [OrderByConstraint('name', descending: false)],
        )
        .map((snapshot) {
          final brands = snapshot.docs
              .map((doc) => BrandModel.fromFirestore(doc))
              .where((brand) => brand.isActive)
              .toList();
          
          // Update cache
          _cachedBrands.assignAll(brands);
          _isBrandsLoaded.value = true;
          
          return brands;
        });
  }

  /// Stream single brand
  Stream<BrandModel?> streamBrand(String brandId) {
    return _firestoreRepo
        .streamDocument(collectionName: 'brands', documentId: brandId)
        .map((doc) => doc.exists ? BrandModel.fromFirestore(doc) : null);
  }

  /// Clear cache
  void clearCache() {
    _cachedBrands.clear();
    _isBrandsLoaded.value = false;
  }
}
