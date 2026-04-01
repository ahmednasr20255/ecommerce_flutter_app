import 'package:get/get.dart';

class ShopController extends GetxController {
  final RxString searchQuery = ''.obs;

  static const List<Map<String, dynamic>> brands = [
    {
      'name': 'Nike',
      'products': 256,
      'image': 'assets/images/products/shoes/shoes_1.png',
    },
    {
      'name': 'Zara',
      'products': 180,
      'image': 'assets/images/products/clothes/clothes_1.png',
    },
    {
      'name': 'Apple',
      'products': 120,
      'image': 'assets/images/products/electronics/electronics_1.png',
    },
    {
      'name': 'Sephora',
      'products': 95,
      'image': 'assets/images/products/Beauty/beauty_1.png',
    },
    {
      'name': 'H&M',
      'products': 210,
      'image': 'assets/images/products/clothes/clothes_2.png',
    },
    {
      'name': 'Adidas',
      'products': 170,
      'image': 'assets/images/products/sports/sports_1.png',
    },
  ];

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  List<Map<String, dynamic>> get filteredBrands {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return brands;
    return brands.where((brand) {
      final name = (brand['name'] as String).toLowerCase();
      return name.contains(query);
    }).toList();
  }
}
