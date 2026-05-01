import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../data/models/product_model.dart';
import '../../../data/repositories/product_repository.dart';

class HomeController extends GetxController {
  final RxInt currentBannerIndex = 0.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedCategory = 'Clothes'.obs;
  final RxMap<String, List<String>> categoryImages =
      <String, List<String>>{}.obs;
  final RxBool _isLoading = false.obs;
  final RxString _errorMessage = ''.obs;

  // Reactive products list from Firestore
  final RxList<ProductModel> _products = <ProductModel>[].obs;
  late final ProductRepository _productRepository;

  // Getters
  List<ProductModel> get products => _products;
  bool get isLoading => _isLoading.value;
  String get errorMessage => _errorMessage.value;

  static const List<String> categories = [
    'Clothes',
    'Electronics',
    'Shoes',
    'Accessories',
    'Beauty',
    'Sports',
  ];

  /// Fetch products from Firestore
  Future<void> fetchProducts() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      debugPrint("Fetching products from Firestore...");

      final products = await _productRepository.getAllProducts();
      
      _products.assignAll(products);
      
      debugPrint("Products loaded: ${products.length}");
    } catch (e) {
      _errorMessage.value = 'Failed to load products';
      debugPrint("Error fetching products: $e");
    } finally {
      _isLoading.value = false;
    }
  }

  /// Refresh products (force fetch from Firestore)
  Future<void> refreshProducts() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      debugPrint("Force refreshing products from Firestore...");

      // Force refresh from repository
      final products = await _productRepository.getAllProducts(forceRefresh: true);
      
      _products.assignAll(products);
      
      debugPrint("Products force refreshed: ${products.length}");
    } catch (e) {
      _errorMessage.value = 'Failed to refresh products';
      debugPrint("Error force refreshing products: $e");
    } finally {
      _isLoading.value = false;
    }
  }

  void onBannerChanged(int index) {
    currentBannerIndex.value = index;
  }

  void changeCategory(String category) {
    selectedCategory.value = category;
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  /// Get filtered products based on search query
  List<ProductModel> get filteredProducts {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return _products;
    return _products.where((product) {
      final title = product.title.toLowerCase();
      final brand = product.brand.toLowerCase();
      return title.contains(query) || brand.contains(query);
    }).toList();
  }

  /// Get products by category
  List<ProductModel> getProductsByCategory(String category) {
    return _products.where((product) {
      // Map category name to categoryId
      final categoryId = _getCategoryId(category);
      return product.categoryId == categoryId;
    }).toList();
  }

  /// Get category ID from category name
  String _getCategoryId(String categoryName) {
    switch (categoryName) {
      case 'Clothes':
        return 'cat_clothes';
      case 'Electronics':
        return 'cat_electronics';
      case 'Shoes':
        return 'cat_shoes';
      case 'Accessories':
        return 'cat_accessories';
      case 'Beauty':
        return 'cat_beauty';
      case 'Sports':
        return 'cat_sports';
      default:
        return 'cat_other';
    }
  }

  List<String> imagesForCategory(String category) {
    return categoryImages[category] ?? const [];
  }

  List<String> get currentCategoryImages =>
      imagesForCategory(selectedCategory.value);

  void loadCategoryImages() {
    categoryImages.assignAll({
      'Clothes': const [
        'assets/images/products/clothes/clothes_1.png',
        'assets/images/products/clothes/clothes_2.png',
      ],
      'Electronics': const [
        'assets/images/products/electronics/electronics_1.png',
      ],
      'Shoes': const [
        'assets/images/products/shoes/shoes_1.png',
      ],
      'Accessories': const [
        'assets/images/products/accessories/accessories_1.png',
      ],
      'Beauty': const [
        'assets/images/products/Beauty/beauty_1.png',
      ],
      'Sports': const [
        'assets/images/products/sports/sports_1.png',
      ],
    });
  }

  @override
  void onInit() {
    super.onInit();
    
    // Initialize ProductRepository
    _productRepository = ProductRepository();
    
    // Load category images
    loadCategoryImages();
    
    // Fetch products from Firestore
    fetchProducts();
  }
}

