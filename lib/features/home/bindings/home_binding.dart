import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/banner_repository.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ProductRepository(), permanent: true);
    Get.put(BannerRepository(), permanent: true);
    Get.put(HomeController(), permanent: true);
  }
}
