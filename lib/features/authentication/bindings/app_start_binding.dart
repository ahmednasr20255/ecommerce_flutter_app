import 'package:get/get.dart';
import '../../../data/controllers/app_start_controller.dart';

/// App Start binding for dependency injection
class AppStartBinding extends Bindings {
  @override
  void dependencies() {
    // Register AppStartController with GetX
    Get.put(AppStartController());
  }
}
