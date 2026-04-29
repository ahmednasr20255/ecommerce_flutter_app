import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../data/models/banner_model.dart';
import '../../../data/repositories/banner_repository.dart';

/// Banner controller for managing banners with GetX
class BannerController extends GetxController {
  final BannerRepository _bannerRepository = BannerRepository();

  // Reactive state variables
  final RxList<BannerModel> _banners = <BannerModel>[].obs;
  final RxBool _isLoading = false.obs;
  final RxString _errorMessage = ''.obs;
  final RxInt _currentBannerIndex = 0.obs;

  // Getters for reactive state
  List<BannerModel> get banners => _banners;
  bool get isLoading => _isLoading.value;
  String get errorMessage => _errorMessage.value;
  int get currentBannerIndex => _currentBannerIndex.value;

  // Computed properties
  bool get hasBanners => _banners.isNotEmpty;
  int get bannerCount => _banners.length;

  @override
  void onInit() {
    super.onInit();
    fetchBanners();
  }

  /// Fetch banners from Firestore
  Future<void> fetchBanners() async {
    try {
      debugPrint("=== BannerController.fetchBanners() START ===");
      
      _isLoading.value = true;
      _errorMessage.value = '';

      debugPrint("Calling BannerRepository.getActiveBanners()...");

      final banners = await _bannerRepository.getActiveBanners();
      
      debugPrint("Repository returned ${banners.length} banners");
      
      // Clear existing banners first
      _banners.clear();
      
      // Add new banners
      _banners.assignAll(banners);
      
      debugPrint("RxList updated. Current banner count: ${_banners.length}");
      debugPrint("BannerController.fetchBanners() COMPLETE ===");
      
      // Force UI update
      update();
    } catch (e) {
      _errorMessage.value = 'Failed to load banners';
      debugPrint("=== BANNER FETCH ERROR ===");
      debugPrint("Error: $e");
      debugPrint("Stack trace: ${StackTrace.current}");
    } finally {
      _isLoading.value = false;
      debugPrint("Loading state set to false");
    }
  }

  /// Refresh banners (force fetch from Firestore)
  Future<void> refreshBanners() async {
    await fetchBanners();
  }

  /// Get banner by index
  BannerModel? getBannerByIndex(int index) {
    if (index >= 0 && index < _banners.length) {
      return _banners[index];
    }
    return null;
  }

  /// Get active banners only (redundant since we only fetch active ones)
  List<BannerModel> get activeBanners {
    return _banners.where((banner) => banner.isActive).toList();
  }

  /// Get banners by target screen
  List<BannerModel> getBannersByTargetScreen(String targetScreen) {
    return _banners.where((banner) => banner.targetScreen == targetScreen).toList();
  }

  /// Navigate to banner target screen
  void navigateToBannerTarget(BannerModel banner) {
    if (banner.targetScreen.isNotEmpty) {
      debugPrint("Navigating to: ${banner.targetScreen}");
      Get.toNamed(banner.targetScreen);
    } else {
      debugPrint("Banner has no target screen");
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage.value = '';
  }

  /// Check if banner exists
  bool hasBanner(String bannerId) {
    return _banners.any((banner) => banner.id == bannerId);
  }

  /// Get banner image URLs as list
  List<String> get bannerImageUrls {
    return _banners.map((banner) => banner.imageUrl).toList();
  }

  /// Search banners by target screen
  List<BannerModel> searchBanners(String query) {
    if (query.isEmpty) return _banners;
    
    final lowerQuery = query.toLowerCase();
    return _banners.where((banner) {
      return banner.targetScreen.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Get first banner (for hero image or featured banner)
  BannerModel? get firstBanner {
    return _banners.isNotEmpty ? _banners.first : null;
  }

  /// Get last banner
  BannerModel? get lastBanner {
    return _banners.isNotEmpty ? _banners.last : null;
  }

  /// Get random banner
  BannerModel? get randomBanner {
    if (_banners.isEmpty) return null;
    final randomIndex = (DateTime.now().millisecondsSinceEpoch % _banners.length);
    return _banners[randomIndex];
  }
}
