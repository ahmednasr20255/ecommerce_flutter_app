import 'package:get/get.dart';

class HomeController extends GetxController {
  final RxInt currentBannerIndex = 0.obs;
  final RxString selectedCategory = 'Clothes'.obs;
  final RxMap<String, List<String>> categoryImages =
      <String, List<String>>{}.obs;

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

