import 'package:get/get.dart';

class HomeController extends GetxController {
  final RxInt currentBannerIndex = 0.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedCategory = 'Clothes'.obs;
  final RxMap<String, List<String>> categoryImages =
      <String, List<String>>{}.obs;

  static const List<Map<String, dynamic>> allProducts = [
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
    {
      'title': 'Sneakers',
      'brand': 'Sneaker Brand',
      'price': 80.0,
      'image': 'assets/images/products/shoes/shoes_1.png',
      'discount': '-30%',
    },
    {
      'title': 'Leather Belt',
      'brand': 'Classic Gear',
      'price': 30.0,
      'image': 'assets/images/products/accessories/accessories_1.png',
      'discount': '-10%',
    },
    {
      'title': 'Bluetooth Headset',
      'brand': 'SoundMax',
      'price': 95.0,
      'image': 'assets/images/products/electronics/electronics_1.png',
      'discount': '-18%',
    },
    {
      'title': 'Skin Care Set',
      'brand': 'Pure Glow',
      'price': 42.0,
      'image': 'assets/images/products/Beauty/beauty_1.png',
      'discount': '-12%',
    },
    {
      'title': 'Training Shorts',
      'brand': 'Active Pro',
      'price': 35.0,
      'image': 'assets/images/products/sports/sports_1.png',
      'discount': '-22%',
    },
  ];

  static const List<String> categories = [
    'Clothes',
    'Electronics',
    'Shoes',
    'Accessories',
    'Beauty',
    'Sports',
  ];

  void onBannerChanged(int index) {
    currentBannerIndex.value = index;
  }

  void changeCategory(String category) {
    selectedCategory.value = category;
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  List<Map<String, dynamic>> get filteredProducts {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return allProducts;
    return allProducts.where((product) {
      final title = (product['title'] as String).toLowerCase();
      final brand = (product['brand'] as String).toLowerCase();
      return title.contains(query) || brand.contains(query);
    }).toList();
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
    loadCategoryImages();
  }
}

