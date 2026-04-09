import 'package:get/get.dart';

import '../models/cart_line_item.dart';

/// Cart state: observable [items]; totals update reactively for UI (e.g. [Obx]).
class CartController extends GetxController {
  final RxList<CartLineItem> items = <CartLineItem>[].obs;

  int get totalQuantity =>
      items.fold<int>(0, (sum, e) => sum + e.quantity);

  /// Sum of `unitPrice × quantity` for all lines.
  double get subtotal =>
      items.fold<double>(0, (sum, e) => sum + e.lineTotal);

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

  /// Adds [line] or merges [line.quantity] into an existing row with the same [CartLineItem.id].
  void addOrIncrementLine(CartLineItem line) {
    final list = items.toList();
    final i = list.indexWhere((e) => e.id == line.id);
    if (i >= 0) {
      final nextQty = list[i].quantity + line.quantity;
      if (nextQty > 99) return;
      list[i] = list[i].copyWith(quantity: nextQty);
    } else {
      list.add(line);
    }
    items.assignAll(list);
  }
}
