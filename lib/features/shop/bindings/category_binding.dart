import 'package:get/get.dart';

import '../controllers/category_controller.dart';
import '../../../data/repositories/category_repository.dart';

/// Binding for category feature
class CategoryBinding extends Bindings {
  @override
  void dependencies() {
    // Register repository as permanent service
    Get.put(CategoryRepository(), permanent: true);
    
    // Register controller
    Get.put(CategoryController(), permanent: true);
  }
}
