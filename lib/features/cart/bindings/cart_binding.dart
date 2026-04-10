import 'package:get/get.dart';

import '../controllers/cart_controller.dart';

class CartBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CartController>()) {
      // Keep one cart for the whole session; survives leaving /cart or product routes.
      Get.put<CartController>(CartController(), permanent: true);
    }
  }
}
