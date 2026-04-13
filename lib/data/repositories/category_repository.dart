import 'package:get/get.dart';

import '../models/category_model.dart';
import 'firestore_repository.dart';

/// Repository for category operations
class CategoryRepository {
  final FirestoreRepository _firestoreRepo = FirestoreRepository();
  final RxList<CategoryModel> _cachedCategories = <CategoryModel>[].obs;
  final RxBool _isCategoriesLoaded = false.obs;

  /// Get cached categories
  List<CategoryModel> get cachedCategories => _cachedCategories;

  /// Check if categories are loaded
  bool get isCategoriesLoaded => _isCategoriesLoaded.value;

  /// Get all categories (with caching)
  Future<List<CategoryModel>> getAllCategories({bool forceRefresh = false}) async {
    if (!forceRefresh && _isCategoriesLoaded.value) {
      return _cachedCategories;
    }

    try {
      final querySnapshot = await _firestoreRepo.queryDocuments(
        collectionName: 'categories',
        constraints: [
          OrderByConstraint('sortOrder', descending: false),
        ],
      );

      final categories = querySnapshot.docs
          .map((doc) => CategoryModel.fromFirestore(doc))
          .where((category) => category.isActive)
          .toList();

      _cachedCategories.assignAll(categories);
      _isCategoriesLoaded.value = true;
      
      return categories;
    } catch (e) {
      rethrow;
    }
  }

  /// Get category by ID
  Future<CategoryModel?> getCategoryById(String categoryId) async {
    try {
      // Check cache first
      final cachedCategory = _cachedCategories.firstWhereOrNull(
        (cat) => cat.id == categoryId,
      );
      if (cachedCategory != null) return cachedCategory;

      // Fetch from Firestore
      final doc = await _firestoreRepo.getDocumentById(
        collectionName: 'categories',
        documentId: categoryId,
      );

      if (!doc.exists) return null;
      return CategoryModel.fromFirestore(doc);
    } catch (e) {
      rethrow;
    }
  }

  /// Create category
  Future<void> createCategory(CategoryModel category) async {
    try {
      await _firestoreRepo.addDocument(
        collectionName: 'categories',
        data: category.toFirestore(),
      );
      
      // Refresh cache
      await getAllCategories(forceRefresh: true);
    } catch (e) {
      rethrow;
    }
  }

  /// Update category
  Future<void> updateCategory(CategoryModel category) async {
    try {
      await _firestoreRepo.updateDocument(
        collectionName: 'categories',
        documentId: category.id,
        data: category.toFirestore(),
      );
      
      // Update cache
      final index = _cachedCategories.indexWhere((cat) => cat.id == category.id);
      if (index != -1) {
        _cachedCategories[index] = category;
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Delete category
  Future<void> deleteCategory(String categoryId) async {
    try {
      await _firestoreRepo.deleteDocument(
        collectionName: 'categories',
        documentId: categoryId,
      );
      
      // Remove from cache
      _cachedCategories.removeWhere((cat) => cat.id == categoryId);
    } catch (e) {
      rethrow;
    }
  }

  /// Toggle category active status
  Future<void> toggleCategoryStatus(String categoryId) async {
    try {
      final category = await getCategoryById(categoryId);
      if (category == null) throw Exception('Category not found');

      final updatedCategory = category.copyWith(isActive: !category.isActive);
      await updateCategory(updatedCategory);
    } catch (e) {
      rethrow;
    }
  }

  /// Reorder categories
  Future<void> reorderCategories(List<CategoryModel> categories) async {
    try {
      final operations = <BatchOperation>[];
      
      for (int i = 0; i < categories.length; i++) {
        final category = categories[i].copyWith(sortOrder: i);
        operations.add(
          UpdateOperation(
            _firestoreRepo.getDocument('categories', category.id),
            {'sortOrder': i},
          ),
        );
        
        // Update cache
        final index = _cachedCategories.indexWhere((cat) => cat.id == category.id);
        if (index != -1) {
          _cachedCategories[index] = category;
        }
      }
      
      await _firestoreRepo.batchWrite(operations);
    } catch (e) {
      rethrow;
    }
  }

  /// Stream categories
  Stream<List<CategoryModel>> streamCategories() {
    return _firestoreRepo
        .streamDocuments(
          collectionName: 'categories',
          constraints: [OrderByConstraint('sortOrder', descending: false)],
        )
        .map((snapshot) {
          final categories = snapshot.docs
              .map((doc) => CategoryModel.fromFirestore(doc))
              .where((category) => category.isActive)
              .toList();
          
          // Update cache
          _cachedCategories.assignAll(categories);
          _isCategoriesLoaded.value = true;
          
          return categories;
        });
  }

  /// Stream single category
  Stream<CategoryModel?> streamCategory(String categoryId) {
    return _firestoreRepo
        .streamDocument(collectionName: 'categories', documentId: categoryId)
        .map((doc) => doc.exists ? CategoryModel.fromFirestore(doc) : null);
  }

  /// Clear cache
  void clearCache() {
    _cachedCategories.clear();
    _isCategoriesLoaded.value = false;
  }
}
