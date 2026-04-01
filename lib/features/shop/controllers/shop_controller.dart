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

  static const Map<String, List<String>> brandNamesByCategory = {
    'Clothes': ['Zara', 'H&M'],
    'Electronics': ['Apple'],
    'Shoes': ['Nike', 'Adidas'],
    'Beauty': ['Sephora'],
    'Furniture': [],
  };

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  // Demo products grouped by category to power the TabBar sections.
  static const Map<String, List<Map<String, dynamic>>> productsByCategory = {
    'Clothes': [
      {
        'title': 'Blue T-Shirt',
        'brand': 'Fashion Co.',
        'price': 25.0,
        'image': 'assets/images/products/clothes/clothes_1.png',
        'discount': '-20%',
      },
      {
        'title': 'Red Dress',
        'brand': 'Fashion Co.',
        'price': 50.0,
        'image': 'assets/images/products/clothes/clothes_2.png',
        'discount': '-15%',
      },
    ],
    'Electronics': [
      {
        'title': 'Bluetooth Headset',
        'brand': 'SoundMax',
        'price': 95.0,
        'image': 'assets/images/products/electronics/electronics_1.png',
        'discount': '-18%',
      },
    ],
    'Shoes': [
      {
        'title': 'Sneakers',
        'brand': 'Sneaker Brand',
        'price': 80.0,
        'image': 'assets/images/products/shoes/shoes_1.png',
        'discount': '-30%',
      },
    ],
    'Beauty': [
      {
        'title': 'Skin Care Set',
        'brand': 'Sephora',
        'price': 42.0,
        'image': 'assets/images/products/Beauty/beauty_1.png',
        'discount': '-12%',
      },
    ],
    'Furniture': [
      // Intentionally left empty if no assets available; UI will handle gracefully.
    ],
  };

  static const Map<String, List<String>> brandShowcaseImages = {
    'Clothes': [
      'assets/images/products/clothes/clothes_1.png',
      'assets/images/products/clothes/clothes_2.png',
    ],
    'Electronics': [
      'assets/images/products/electronics/electronics_1.png',
    ],
    'Shoes': [
      'assets/images/products/shoes/shoes_1.png',
    ],
    'Beauty': [
      'assets/images/products/Beauty/beauty_1.png',
    ],
    'Furniture': [
      // No images available; UI will render an empty row safely.
    ],
  };

  List<Map<String, dynamic>> productsFor(String category) {
    return productsByCategory[category] ?? const [];
  }

  List<String> showcaseFor(String category) {
    return brandShowcaseImages[category] ?? const [];
  }

  List<Map<String, dynamic>> get filteredBrands {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return brands;
    return brands.where((brand) {
      final name = (brand['name'] as String).toLowerCase();
      return name.contains(query);
    }).toList();
  }

  List<Map<String, dynamic>> brandsForCategory(String category) {
    final allowed = brandNamesByCategory[category] ?? const <String>[];
    final query = searchQuery.value.trim().toLowerCase();
    return brands.where((b) {
      final name = b['name'] as String;
      final inCategory = allowed.contains(name);
      final matchesSearch = query.isEmpty || name.toLowerCase().contains(query);
      return inCategory && matchesSearch;
    }).toList();
  }
}
