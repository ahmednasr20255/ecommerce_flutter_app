import 'package:get/get.dart';
import '../../../data/controllers/auth_controller.dart';

/// Authentication binding for dependency injection
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    // Dependencies are already registered in main.dart with Get.put()
    // Only register AuthController here
    Get.lazyPut(() => AuthController());
  }
}
