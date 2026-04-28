import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../data/models/category_model.dart';
import '../../../data/repositories/category_repository.dart';

/// Category controller for managing categories with GetX
class CategoryController extends GetxController {
  final CategoryRepository _categoryRepository = CategoryRepository();

  // Reactive state variables
  final RxList<CategoryModel> _categories = <CategoryModel>[].obs;
  final RxBool _isLoading = false.obs;
  final RxBool _isInitialized = false.obs;
  final RxString _errorMessage = ''.obs;

  // Getters for reactive state
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading.value;
  bool get isInitialized => _isInitialized.value;
  String get errorMessage => _errorMessage.value;

  // Computed properties
  bool get hasCategories => _categories.isNotEmpty;
  int get categoryCount => _categories.length;

  @override
  void onInit() {
    super.onInit();
    _fetchCategories();
  }

  /// Fetch categories only once and cache them
  Future<void> _fetchCategories() async {
    // Prevent multiple fetch calls
    if (_isInitialized.value) {
      debugPrint("Categories already cached, skipping fetch...");
      return;
    }

    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      debugPrint("Fetching categories...");

      final categories = await _categoryRepository.getAllCategories();
      
      _categories.assignAll(categories);
      _isInitialized.value = true;
      
      debugPrint("Categories fetched and cached successfully: ${categories.length} items");
    } catch (e) {
      _errorMessage.value = 'Failed to load categories';
      debugPrint("Error fetching categories: $e");
    } finally {
      _isLoading.value = false;
    }
  }

  /// Get categories (ensures they're loaded)
  List<CategoryModel> getCategories() {
    if (!_isInitialized.value) {
      _fetchCategories();
    }
    return _categories;
  }

  /// Get category by ID
  CategoryModel? getCategoryById(String categoryId) {
    try {
      return _categories.firstWhere((category) => category.id == categoryId);
    } catch (e) {
      return null;
    }
  }

  /// Get category by name
  CategoryModel? getCategoryByName(String categoryName) {
    try {
      return _categories.firstWhere(
        (category) => category.name.toLowerCase() == categoryName.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Get active categories only
  List<CategoryModel> get activeCategories {
    return _categories.where((category) => category.isActive).toList();
  }

  /// Get categories sorted by sort order
  List<CategoryModel> get sortedCategories {
    final sorted = List<CategoryModel>.from(_categories);
    sorted.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return sorted;
  }

  /// Refresh categories (force fetch from Firestore)
  Future<void> refreshCategories() async {
    _isInitialized.value = false; // Reset initialization flag
    await _fetchCategories();
  }

  /// Clear error message
  void clearError() {
    _errorMessage.value = '';
  }

  /// Check if category exists
  bool hasCategory(String categoryId) {
    return _categories.any((category) => category.id == categoryId);
  }

  /// Get category names as list
  List<String> get categoryNames {
    return _categories.map((category) => category.name).toList();
  }

  /// Search categories by name
  List<CategoryModel> searchCategories(String query) {
    if (query.isEmpty) return _categories;
    
    final lowerQuery = query.toLowerCase();
    return _categories.where((category) {
      return category.name.toLowerCase().contains(lowerQuery) ||
          (category.description?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }
}
