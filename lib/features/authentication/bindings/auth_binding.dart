import 'package:get/get.dart';
import '../../../data/controllers/auth_controller.dart';

/// Authentication binding for dependency injection
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    // Register AuthController with GetX
    Get.lazyPut(() => AuthController());
  }
}
