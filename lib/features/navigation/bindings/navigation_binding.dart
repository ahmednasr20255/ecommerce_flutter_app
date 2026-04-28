import 'package:get/get.dart';

import '../controllers/navigation_controller.dart';
import '../../shop/controllers/category_controller.dart';
import '../../../data/repositories/category_repository.dart';

class NavigationBinding extends Bindings {
  @override
  void dependencies() {
    // Register core repositories
    if (!Get.isRegistered<CategoryRepository>()) {
      Get.put<CategoryRepository>(CategoryRepository(), permanent: true);
    }
    
    // Register controllers
    Get.lazyPut<NavigationController>(() => NavigationController());
    Get.lazyPut<CategoryController>(() => CategoryController());
  }
}

