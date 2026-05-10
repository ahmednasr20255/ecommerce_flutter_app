import 'package:get/get.dart';

import '../controllers/images_controller.dart';

/// Product binding for dependency injection
class ProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ImagesController>(() => ImagesController());
  }
}
