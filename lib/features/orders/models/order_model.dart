import '../../addresses/models/user_address.dart';
import '../../cart/models/cart_line_item.dart';

/// Local order snapshot (no backend): lines + checkout context at time of purchase.
class OrderModel {
  const OrderModel({
    required this.id,
    required this.cartItems,
    required this.date,
    required this.shippingAddress,
    required this.paymentMethodLabel,
    required this.shippingFee,
    this.tax = 0,
  });

  final String id;
  final List<CartLineItem> cartItems;
  final DateTime date;
  final UserAddress shippingAddress;
  final String paymentMethodLabel;
  final double shippingFee;
  final double tax;

  int get lineCount => cartItems.length;

  int get itemCount =>
      cartItems.fold<int>(0, (sum, e) => sum + e.quantity);

  double get itemsSubtotal =>
      cartItems.fold<double>(0, (sum, e) => sum + e.lineTotal);

  double get grandTotal => itemsSubtotal + shippingFee + tax;
}
