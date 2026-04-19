import 'package:get/get.dart';

import '../../../data/controllers/auth_controller.dart';
import '../controllers/verify_email_controller.dart';

class VerifyEmailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController());
    Get.lazyPut<VerifyEmailController>(() => VerifyEmailController());
  }
}

