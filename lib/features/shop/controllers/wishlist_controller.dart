import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Wishlist state; products keyed by [image] path (stable in this app).
class WishlistController extends GetxController {
  final RxList<Map<String, dynamic>> favorites = <Map<String, dynamic>>[].obs;

  String _key(Map<String, dynamic> product) {
    // Create a unique key using multiple fields to avoid collisions
    final id = product['id']?.toString() ?? '';
    final title = product['title']?.toString() ?? '';
    final brand = product['brand']?.toString() ?? '';
    final price = product['price']?.toString() ?? '';
    
    // Use ID if available, otherwise combine title, brand, and price
    if (id.isNotEmpty) return id;
    return '${title}_${brand}_$price';
  }

  bool isFavorite(Map<String, dynamic> product) {
    final k = _key(product);
    debugPrint('Wishlist: Checking if product is favorite. Key: $k, Product ID: ${product['id']}, Image: ${product['image']}');
    return favorites.any((e) => _key(e) == k);
  }

  void toggleFavorite(Map<String, dynamic> product) {
    final k = _key(product);
    final i = favorites.indexWhere((e) => _key(e) == k);
    if (i >= 0) {
      favorites.removeAt(i);
    } else {
      favorites.add(Map<String, dynamic>.from(product));
    }
  }

  List<Map<String, dynamic>> get favoriteProducts => favorites.toList();
}
