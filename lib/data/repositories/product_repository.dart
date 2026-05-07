import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String _collection = 'products';

  /// Get all products
  Future<List<ProductModel>> getAllProducts() async {
    try {
      final snapshot = await _firestore.collection(_collection).get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return ProductModel.fromFirestore(data, doc.id);
      }).toList();
    } catch (e) {
      throw Exception('Error fetching products: $e');
    }
  }

  /// Get products by category
  Future<List<ProductModel>> getProductsByCategory(String categoryId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('categoryId', isEqualTo: categoryId)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return ProductModel.fromFirestore(data, doc.id);
      }).toList();
    } catch (e) {
      throw Exception('Error fetching category products: $e');
    }
  }

  /// Create product
  Future<void> createProduct(ProductModel product) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(product.id)
          .set(product.toFirestore());
    } catch (e) {
      throw Exception('Error creating product: $e');
    }
  }

  /// Delete product
  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore.collection(_collection).doc(productId).delete();
    } catch (e) {
      throw Exception('Error deleting product: $e');
    }
  }

  /// Get single product
  Future<ProductModel?> getProductById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();

      if (!doc.exists) return null;

      return ProductModel.fromFirestore(doc.data()!, doc.id);
    } catch (e) {
      throw Exception('Error fetching product: $e');
    }
  }
}
