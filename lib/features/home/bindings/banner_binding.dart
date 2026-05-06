import 'package:get/get.dart';

import '../controllers/banner_controller.dart';
import '../../../data/repositories/banner_repository.dart';

/// Binding for banner-related dependencies
class BannerBinding extends Bindings {
  @override
  void dependencies() {
    // Register repositories
    Get.lazyPut<BannerRepository>(() => BannerRepository());
    
    // Register controllers
    Get.lazyPut<BannerController>(() => BannerController());
  }
}
