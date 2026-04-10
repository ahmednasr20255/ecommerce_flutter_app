import 'package:get/get.dart';

import '../controllers/orders_controller.dart';

class OrdersBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<OrdersController>()) {
      // Survives Get.offAllNamed (e.g. checkout success → menu) so order history is kept.
      Get.put<OrdersController>(OrdersController(), permanent: true);
    }
  }
}
