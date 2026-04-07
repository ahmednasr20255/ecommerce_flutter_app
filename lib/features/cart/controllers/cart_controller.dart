import 'package:get/get.dart';

import '../models/cart_line_item.dart';

class CartController extends GetxController {
  final RxList<CartLineItem> items = <CartLineItem>[].obs;

  int get totalQuantity =>
      items.fold<int>(0, (sum, e) => sum + e.quantity);

  double get subtotal =>
      items.fold<double>(0, (sum, e) => sum + e.lineTotal);

  @override
  void onInit() {
    super.onInit();
    if (items.isEmpty) {
      items.addAll(_demoLines);
    }
  }

  void incrementQuantity(String id) {
    final list = items.toList();
    final i = list.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final q = list[i].quantity;
    if (q >= 99) return;
    list[i] = list[i].copyWith(quantity: q + 1);
    items.assignAll(list);
  }

  void decrementQuantity(String id) {
    final list = items.toList();
    final i = list.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final q = list[i].quantity;
    if (q <= 1) {
      list.removeAt(i);
      items.assignAll(list);
      return;
    }
    list[i] = list[i].copyWith(quantity: q - 1);
    items.assignAll(list);
  }

  void removeLine(String id) {
    items.removeWhere((e) => e.id == id);
  }

  static const List<CartLineItem> _demoLines = [
    CartLineItem(
      id: 'blue-tshirt-m-black',
      image: 'assets/images/products/clothes/clothes_1.png',
      brand: 'Zara',
      title: 'Blue T-Shirt',
      size: 'M',
      color: 'Black',
      unitPrice: 25.0,
      quantity: 2,
    ),
    CartLineItem(
      id: 'sneakers-42-white',
      image: 'assets/images/products/shoes/shoes_1.png',
      brand: 'Nike',
      title: 'Sneakers',
      size: '42',
      color: 'White',
      unitPrice: 80.0,
      quantity: 1,
    ),
    CartLineItem(
      id: 'headset-onesize-black',
      image: 'assets/images/products/electronics/electronics_1.png',
      brand: 'SoundMax',
      title: 'Bluetooth Headset',
      size: 'One size',
      color: 'Graphite',
      unitPrice: 95.0,
      quantity: 1,
    ),
  ];
}
