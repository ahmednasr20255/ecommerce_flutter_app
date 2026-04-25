import 'package:get/get.dart';

import '../controllers/profile_controller.dart';

/// Binding for user profile functionality
class UserBinding extends Bindings {
  @override
  void dependencies() {
    // Register ProfileController with its dependencies
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}
