import 'package:get/get.dart';

import '../controllers/forget_password_controller.dart';

/// Dependency injection binding for ForgetPassword functionality
class ForgetPasswordBinding extends Bindings {
  @override
  void dependencies() {
    // Register ForgetPasswordController
    Get.lazyPut<ForgetPasswordController>(() => ForgetPasswordController());
  }
}
