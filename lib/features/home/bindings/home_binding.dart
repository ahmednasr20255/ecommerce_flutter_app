import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../controllers/banner_controller.dart';
import '../../../data/repositories/banner_repository.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // Register repository
    Get.put<BannerRepository>(BannerRepository(), permanent: true);
    
    // Register controllers
    Get.put<BannerController>(BannerController(), permanent: true);
    Get.lazyPut<HomeController>(() => HomeController());
  }
}
