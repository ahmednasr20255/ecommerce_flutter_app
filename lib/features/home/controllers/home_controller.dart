import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/product_model.dart';
import '../../../data/models/banner_model.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/banner_repository.dart';

class HomeController extends GetxController {
  final ProductRepository productRepo = Get.find();
  final BannerRepository bannerRepo = Get.find();

  final RxInt currentBannerIndex = 0.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedCategory = 'Clothes'.obs;
  final RxMap<String, List<String>> categoryImages =
      <String, List<String>>{}.obs;

  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxBool isLoadingProducts = false.obs;

  final RxList<BannerModel> banners = <BannerModel>[].obs;
  final RxBool isLoadingBanners = false.obs;

  final PageController pageController = PageController();
  final RxInt currentIndex = 0.obs;

  Timer? _bannerTimer;

  static const List<String> categories = [
    'Clothes',
    'Electronics',
    'Shoes',
    'Accessories',
    'Beauty',
    'Sports',
  ];

  @override
  void onInit() {
    super.onInit();

    loadCategoryImages();
    fetchProducts();
    fetchBanners();
    startAutoPlay();
  }

  @override
  void onClose() {
    _bannerTimer?.cancel();
    pageController.dispose();
    super.onClose();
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

  List<ProductModel> get filteredProducts {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return products;

    return products.where((product) {
      final title = product.title.toLowerCase();
      final brand = product.brand.toLowerCase();
      return title.contains(query) || brand.contains(query);
    }).toList();
  }

  void startAutoPlay() {
    _bannerTimer?.cancel();

    _bannerTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (banners.isEmpty || !pageController.hasClients) return;

      int nextPage = currentIndex.value + 1;

      if (nextPage >= banners.length) {
        nextPage = 0;
      }

      pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );

      currentIndex.value = nextPage;
    });
  }

  void loadCategoryImages() {
    categoryImages.assignAll({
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
      'Accessories': [
        'assets/images/products/accessories/accessories_1.png',
      ],
      'Beauty': [
        'assets/images/products/Beauty/beauty_1.png',
      ],
      'Sports': [
        'assets/images/products/sports/sports_1.png',
      ],
    });
  }

  Future<void> fetchProducts() async {
    try {
      isLoadingProducts.value = true;

      final result = await productRepo.getAllProducts();
      products.assignAll(result);

      debugPrint('[HOME] Products fetched: ${products.length}');
    } catch (e) {
      debugPrint('[HOME] Error fetching products: $e');
      products.clear();
    } finally {
      isLoadingProducts.value = false;
    }
  }

  Future<void> fetchBanners() async {
    try {
      isLoadingBanners.value = true;

      final result = await bannerRepo.getAllBanners();
      banners.assignAll(result);

      debugPrint('[HOME] Banners fetched: ${banners.length}');
    } catch (e) {
      debugPrint('[HOME] Error fetching banners: $e');
      banners.clear();
    } finally {
      isLoadingBanners.value = false;
    }
  }
}
