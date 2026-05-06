import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/repositories/banner_repository.dart';
import '../../../data/models/banner_model.dart';

/// Controller for managing banner data and state
class BannerController extends GetxController {
  static BannerController get instance => Get.find();

  final RxList<BannerModel> banners = <BannerModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxInt currentPage = 0.obs;

  final BannerRepository _repository = BannerRepository();

  @override
  void onInit() {
    super.onInit();
    fetchBanners();
  }

  /// Fetch banners from Firestore
  Future<void> fetchBanners() async {
    try {
      isLoading.value = true;
      
      final bannerList = await _repository.fetchActiveBanners();
      banners.assignAll(bannerList);
      
      debugPrint('Banners fetched: ${banners.length} items');
      
      // Handle empty banners case
      if (banners.isEmpty) {
        debugPrint('No banners available - collection may not exist yet');
      }
    } catch (e) {
      debugPrint('Error fetching banners: $e');
      // Don't show snackbar here since repository already handles it
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh banners
  Future<void> refreshBanners() async {
    await fetchBanners();
  }

  /// Navigate to banner target screen
  void navigateToBannerScreen(BannerModel banner) {
    try {
      if (banner.targetScreen.isNotEmpty) {
        Get.toNamed(banner.targetScreen);
      }
    } catch (e) {
      debugPrint('Error navigating to banner screen: $e');
      Get.snackbar('Error', 'Unable to navigate to target screen');
    }
  }

  /// Handle page change for dot indicators
  void onPageChanged(int index) {
    currentPage.value = index;
  }

  /// Get current banner for dot indicators
  BannerModel? get currentBanner {
    if (banners.isEmpty || currentPage.value >= banners.length) {
      return null;
    }
    return banners[currentPage.value];
  }

  /// Check if banners are available
  bool get hasBanners => banners.isNotEmpty;

  /// Get banner count
  int get bannerCount => banners.length;
}
