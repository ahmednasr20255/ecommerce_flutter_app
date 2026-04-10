import 'package:get/get.dart';

import '../../addresses/models/user_address.dart';
import '../../cart/models/cart_line_item.dart';
import '../models/order_model.dart';

/// In-memory order history (replace with API later).
class OrdersController extends GetxController {
  final RxList<OrderModel> orders = <OrderModel>[].obs;

  int _nextNumericId = 20500;

  /// Appends a new order from a **copy** of current cart lines, then callers clear the cart.
  void addOrderFromCartLines(
    List<CartLineItem> lines, {
    required UserAddress shippingAddress,
    required String paymentMethodLabel,
    required double shippingFee,
    double tax = 0,
  }) {
    if (lines.isEmpty) return;
    final id = '${_nextNumericId++}';
    final snapshot = List<CartLineItem>.from(lines);
    orders.insert(
      0,
      OrderModel(
        id: id,
        cartItems: snapshot,
        date: DateTime.now(),
        shippingAddress: shippingAddress,
        paymentMethodLabel: paymentMethodLabel,
        shippingFee: shippingFee,
        tax: tax,
      ),
    );
  }
}
