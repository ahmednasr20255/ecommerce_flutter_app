import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import '../models/cart_line_item.dart';
import '../widgets/cart_checkout_bar.dart';
import '../widgets/cart_item_card.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late final CartController _cart;
  late List<CartLineItem> _lines;

  @override
  void initState() {
    super.initState();
    _cart = Get.find<CartController>();
    _lines = List<CartLineItem>.from(_cart.items);
  }

  /// Sum of [unitPrice × quantity] for all lines; updates whenever [_lines] changes.
  double get _orderTotal =>
      _lines.fold<double>(0, (sum, e) => sum + e.lineTotal);

  void _pushToCartController() {
    _cart.items.assignAll(List<CartLineItem>.from(_lines));
  }

  void _incrementQuantity(String id) {
    final i = _lines.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final q = _lines[i].quantity;
    if (q >= 99) return;
    setState(() {
      _lines[i] = _lines[i].copyWith(quantity: q + 1);
    });
    _pushToCartController();
  }

  void _decrementQuantity(String id) {
    final i = _lines.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final q = _lines[i].quantity;
    setState(() {
      if (q <= 1) {
        _lines.removeAt(i);
      } else {
        _lines[i] = _lines[i].copyWith(quantity: q - 1);
      }
    });
    _pushToCartController();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Cart',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Get.back(),
        ),
      ),
      body: _lines.isEmpty
          ? _EmptyCartBody(colorScheme: colorScheme, theme: theme)
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              itemCount: _lines.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final item = _lines[index];
                return CartItemCard(
                  item: item,
                  onIncrement: () => _incrementQuantity(item.id),
                  onDecrement: () => _decrementQuantity(item.id),
                );
              },
            ),
      bottomNavigationBar: _lines.isEmpty
          ? const SizedBox.shrink()
          : CartCheckoutBar(
              totalAmount: _orderTotal,
              onCheckout: () {},
            ),
    );
  }
}

class _EmptyCartBody extends StatelessWidget {
  const _EmptyCartBody({
    required this.colorScheme,
    required this.theme,
  });

  final ColorScheme colorScheme;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 64,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 20),
            Text(
              'Your cart is empty',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Browse the store and add items you love.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
