import 'package:get/get.dart';

/// Wishlist state; products keyed by [image] path (stable in this app).
class WishlistController extends GetxController {
  final RxList<Map<String, dynamic>> favorites = <Map<String, dynamic>>[].obs;

  String _key(Map<String, dynamic> product) => product['image'] as String;

  bool isFavorite(Map<String, dynamic> product) {
    final k = _key(product);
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
