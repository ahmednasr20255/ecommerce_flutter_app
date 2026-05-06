import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../controllers/banner_controller.dart';
import '../../../data/repositories/banner_repository.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // Register repositories
    Get.lazyPut<BannerRepository>(() => BannerRepository());
    
    // Register controllers
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<BannerController>(() => BannerController());
  }
}
