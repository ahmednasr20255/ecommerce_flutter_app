import 'package:flutter/material.dart';

import '../../cart/models/cart_line_item.dart';
import '../../cart/widgets/cart_item_card.dart';

/// Vertical list of [CartItemCard]s for order review: image, brand, title,
/// attributes, and **line total** only (no quantity controls or qty badge).
class OrderReviewSection extends StatelessWidget {
  const OrderReviewSection({
    super.key,
    required this.items,
    this.spacing = 12,
  });

  final List<CartLineItem> items;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(height: spacing),
          CartItemCard(
            item: items[i],
            orderReviewLayout: true,
            quantityControlsEnabled: false,
            onIncrement: () {},
            onDecrement: () {},
          ),
        ],
      ],
    );
  }
}
