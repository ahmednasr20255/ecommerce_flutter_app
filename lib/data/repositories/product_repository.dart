import 'package:get/get.dart';

import '../models/product_model.dart';
import 'firestore_repository.dart';

/// Repository for product operations
class ProductRepository {
  final FirestoreRepository _firestoreRepo = FirestoreRepository();
  final RxList<ProductModel> _cachedProducts = <ProductModel>[].obs;
  final RxBool _isProductsLoaded = false.obs;

  /// Get cached products
  List<ProductModel> get cachedProducts => _cachedProducts;

  /// Check if products are loaded
  bool get isProductsLoaded => _isProductsLoaded.value;

  /// Get all products (with caching)
  Future<List<ProductModel>> getAllProducts({bool forceRefresh = false}) async {
    if (!forceRefresh && _isProductsLoaded.value) {
      return _cachedProducts;
    }

    try {
      final querySnapshot = await _firestoreRepo.queryDocuments(
        collectionName: 'products',
        constraints: [
          OrderByConstraint('createdAt', descending: true),
        ],
      );

      final products = querySnapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .where((product) => product.isActive)
          .toList();

      _cachedProducts.assignAll(products);
      _isProductsLoaded.value = true;
      
      return products;
    } catch (e) {
      rethrow;
    }
  }

  /// Get product by ID
  Future<ProductModel?> getProductById(String productId) async {
    try {
      // Check cache first
      final cachedProduct = _cachedProducts.firstWhereOrNull(
        (product) => product.id == productId,
      );
      if (cachedProduct != null) return cachedProduct;

      // Fetch from Firestore
      final doc = await _firestoreRepo.getDocumentById(
        collectionName: 'products',
        documentId: productId,
      );

      if (!doc.exists) return null;
      return ProductModel.fromFirestore(doc);
    } catch (e) {
      rethrow;
    }
  }

  /// Get products by category
  Future<List<ProductModel>> getProductsByCategory(String categoryId) async {
    try {
      final querySnapshot = await _firestoreRepo.queryDocuments(
        collectionName: 'products',
        constraints: [
          WhereConstraint('categoryId', '==', categoryId),
          WhereConstraint('isActive', '==', true),
          OrderByConstraint('createdAt', descending: true),
        ],
      );

      return querySnapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Get products by brand
  Future<List<ProductModel>> getProductsByBrand(String brandName) async {
    try {
      final querySnapshot = await _firestoreRepo.queryDocuments(
        collectionName: 'products',
        constraints: [
          WhereConstraint('brand', '==', brandName),
          WhereConstraint('isActive', '==', true),
          OrderByConstraint('createdAt', descending: true),
        ],
      );

      return querySnapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Get featured products
  Future<List<ProductModel>> getFeaturedProducts({int limit = 10}) async {
    try {
      final querySnapshot = await _firestoreRepo.queryDocuments(
        collectionName: 'products',
        constraints: [
          WhereConstraint('isActive', '==', true),
          WhereConstraint('isFeatured', '==', true),
          OrderByConstraint('createdAt', descending: true),
        ],
        limit: limit,
      );

      return querySnapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Search products
  Future<List<ProductModel>> searchProducts({
    required String query,
    String? categoryId,
    String? brand,
    double? minPrice,
    double? maxPrice,
    int? limit,
  }) async {
    try {
      final constraints = <QueryConstraint>[
        WhereConstraint('isActive', '==', true),
      ];

      if (categoryId != null) {
        constraints.add(WhereConstraint('categoryId', '==', categoryId));
      }

      if (brand != null) {
        constraints.add(WhereConstraint('brand', '==', brand));
      }

      constraints.add(OrderByConstraint('createdAt', descending: true));

      final querySnapshot = await _firestoreRepo.queryDocuments(
        collectionName: 'products',
        constraints: constraints,
        limit: limit,
      );

      final products = querySnapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();

      // Apply text search and price filters (client-side for now)
      final lowercaseQuery = query.toLowerCase();
      return products.where((product) {
        // Text search
        final matchesText = query.isEmpty ||
            product.title.toLowerCase().contains(lowercaseQuery) ||
            product.description.toLowerCase().contains(lowercaseQuery) ||
            product.brand.toLowerCase().contains(lowercaseQuery) ||
            product.tags.any((tag) => tag.toLowerCase().contains(lowercaseQuery));

        // Price filter
        final matchesPrice = (minPrice == null || product.minPrice >= minPrice) &&
            (maxPrice == null || product.maxPrice <= maxPrice);

        return matchesText && matchesPrice;
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Create product
  Future<void> createProduct(ProductModel product) async {
    try {
      await _firestoreRepo.addDocument(
        collectionName: 'products',
        data: product.toFirestore(),
      );
      
      // Refresh cache
      await getAllProducts(forceRefresh: true);
    } catch (e) {
      rethrow;
    }
  }

  /// Update product
  Future<void> updateProduct(ProductModel product) async {
    try {
      await _firestoreRepo.updateDocument(
        collectionName: 'products',
        documentId: product.id,
        data: product.toFirestore(),
      );
      
      // Update cache
      final index = _cachedProducts.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        _cachedProducts[index] = product;
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Delete product
  Future<void> deleteProduct(String productId) async {
    try {
      await _firestoreRepo.deleteDocument(
        collectionName: 'products',
        documentId: productId,
      );
      
      // Remove from cache
      _cachedProducts.removeWhere((product) => product.id == productId);
    } catch (e) {
      rethrow;
    }
  }

  /// Toggle product active status
  Future<void> toggleProductStatus(String productId) async {
    try {
      final product = await getProductById(productId);
      if (product == null) throw Exception('Product not found');

      final updatedProduct = product.copyWith(
        isActive: !product.isActive,
        updatedAt: DateTime.now(),
      );
      await updateProduct(updatedProduct);
    } catch (e) {
      rethrow;
    }
  }

  /// Toggle product featured status
  Future<void> toggleProductFeaturedStatus(String productId) async {
    try {
      final product = await getProductById(productId);
      if (product == null) throw Exception('Product not found');

      final updatedProduct = product.copyWith(
        isFeatured: !product.isFeatured,
        updatedAt: DateTime.now(),
      );
      await updateProduct(updatedProduct);
    } catch (e) {
      rethrow;
    }
  }

  /// Update product stock
  Future<void> updateProductStock(
    String productId, 
    String variationId, 
    int newStock,
  ) async {
    try {
      final product = await getProductById(productId);
      if (product == null) throw Exception('Product not found');

      // Find and update the variation
      final updatedVariations = product.variations.map((variation) {
        if (variation.id == variationId) {
          return ProductVariation(
            id: variation.id,
            size: variation.size,
            color: variation.color,
            price: variation.price,
            stock: newStock,
            image: variation.image,
          );
        }
        return variation;
      }).toList();

      final updatedProduct = product.copyWith(
        variations: updatedVariations,
        updatedAt: DateTime.now(),
      );
      
      await updateProduct(updatedProduct);
    } catch (e) {
      rethrow;
    }
  }

  /// Decrement product stock
  Future<void> decrementProductStock(
    String productId, 
    String variationId, 
    {int decrement = 1}
  ) async {
    try {
      final product = await getProductById(productId);
      if (product == null) throw Exception('Product not found');

      final variation = product.variations.firstWhereOrNull((v) => v.id == variationId);
      if (variation == null) throw Exception('Product variation not found');

      final newStock = (variation.stock - decrement).clamp(0, double.infinity).toInt();
      await updateProductStock(productId, variationId, newStock);
    } catch (e) {
      rethrow;
    }
  }

  /// Get related products (same category, different product)
  Future<List<ProductModel>> getRelatedProducts(
    String productId, 
    {int limit = 8}
  ) async {
    try {
      final product = await getProductById(productId);
      if (product == null) return [];

      final querySnapshot = await _firestoreRepo.queryDocuments(
        collectionName: 'products',
        constraints: [
          WhereConstraint('categoryId', '==', product.categoryId),
          WhereConstraint('isActive', '==', true),
          OrderByConstraint('createdAt', descending: true),
        ],
        limit: limit + 1, // Get one extra to exclude current product
      );

      return querySnapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .where((p) => p.id != productId)
          .take(limit)
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Stream products
  Stream<List<ProductModel>> streamProducts({
    String? categoryId,
    String? brand,
    bool? featured,
  }) {
    final constraints = <QueryConstraint>[
      WhereConstraint('isActive', '==', true),
    ];

    if (categoryId != null) {
      constraints.add(WhereConstraint('categoryId', '==', categoryId));
    }

    if (brand != null) {
      constraints.add(WhereConstraint('brand', '==', brand));
    }

    if (featured != null) {
      constraints.add(WhereConstraint('isFeatured', '==', featured));
    }

    constraints.add(OrderByConstraint('createdAt', descending: true));

    return _firestoreRepo
        .streamDocuments(collectionName: 'products', constraints: constraints)
        .map((snapshot) {
          final products = snapshot.docs
              .map((doc) => ProductModel.fromFirestore(doc))
              .toList();
          
          // Update cache
          if (categoryId == null && brand == null && featured == null) {
            _cachedProducts.assignAll(products);
            _isProductsLoaded.value = true;
          }
          
          return products;
        });
  }

  /// Stream single product
  Stream<ProductModel?> streamProduct(String productId) {
    return _firestoreRepo
        .streamDocument(collectionName: 'products', documentId: productId)
        .map((doc) => doc.exists ? ProductModel.fromFirestore(doc) : null);
  }

  /// Clear cache
  void clearCache() {
    _cachedProducts.clear();
    _isProductsLoaded.value = false;
  }
}
