import 'package:flutter/material.dart';

import '../../../common/widgets/controls/t_quantity_control.dart';
import '../models/cart_line_item.dart';

/// Cart line: image (left) + brand, title, attributes, price, optional qty controls.
/// Uses [Row] + [Expanded] and scales image from available width for responsiveness.
class CartItemCard extends StatelessWidget {
  const CartItemCard({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    this.quantityControlsEnabled = true,
    this.orderReviewLayout = false,
  });

  final CartLineItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  /// When `false`, hides [TQuantityControl] (e.g. checkout read-only with qty badge).
  final bool quantityControlsEnabled;

  /// Read-only review: no stepper, no qty badge, no unit×qty line — **line total** price only.
  final bool orderReviewLayout;

  bool get _interactiveQty => quantityControlsEnabled && !orderReviewLayout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card.filled(
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final imageExtent = (maxW * 0.24).clamp(72.0, 104.0);
            final gap = (maxW * 0.035).clamp(10.0, 16.0);

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: imageExtent,
                  height: imageExtent,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ColoredBox(
                      color: colorScheme.surfaceContainerHigh.withValues(alpha: 0.6),
                      child: Image.asset(
                        item.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.image_not_supported_outlined,
                          color: colorScheme.onSurfaceVariant,
                          size: imageExtent * 0.35,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: gap),
                Expanded(
                  child: _CartItemDetails(
                    item: item,
                    onIncrement: onIncrement,
                    onDecrement: onDecrement,
                    interactiveQty: _interactiveQty,
                    orderReviewLayout: orderReviewLayout,
                    contentMaxWidth: maxW - imageExtent - gap,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CartItemDetails extends StatelessWidget {
  const _CartItemDetails({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.interactiveQty,
    required this.orderReviewLayout,
    required this.contentMaxWidth,
  });

  final CartLineItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool interactiveQty;
  final bool orderReviewLayout;
  final double contentMaxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final baseStyle = theme.textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
      height: 1.35,
    );
    const labelWeight = FontWeight.w700;

    final attributeLine = Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          TextSpan(
            text: 'Size: ',
            style: baseStyle?.copyWith(
              fontWeight: labelWeight,
              color: colorScheme.onSurface.withValues(alpha: 0.85),
            ),
          ),
          TextSpan(
            text: item.size,
            style: baseStyle?.copyWith(color: colorScheme.onSurface),
          ),
          TextSpan(
            text: '  |  ',
            style: baseStyle?.copyWith(
              color: colorScheme.outlineVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          TextSpan(
            text: 'Color: ',
            style: baseStyle?.copyWith(
              fontWeight: labelWeight,
              color: colorScheme.onSurface.withValues(alpha: 0.85),
            ),
          ),
          TextSpan(
            text: item.color,
            style: baseStyle?.copyWith(color: colorScheme.onSurface),
          ),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );

    final lineTotal = item.lineTotal;
    final priceStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w800,
      color: colorScheme.primary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final Widget priceBlock = orderReviewLayout
        ? Text('\$${lineTotal.toStringAsFixed(2)}', style: priceStyle)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('\$${lineTotal.toStringAsFixed(2)}', style: priceStyle),
              if (item.quantity > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    '\$${item.unitPrice.toStringAsFixed(2)} × ${item.quantity}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          );

    final stepper = TQuantityControl(
      quantity: item.quantity,
      onDecrement: onDecrement,
      onIncrement: onIncrement,
    );

    final qtyBadge = _ReadOnlyQuantityBadge(quantity: item.quantity);

    final stackPriceAndStepper = contentMaxWidth < 168;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.brand,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          item.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        attributeLine,
        const SizedBox(height: 12),
        if (orderReviewLayout)
          priceBlock
        else if (!interactiveQty && stackPriceAndStepper) ...[
          priceBlock,
          const SizedBox(height: 8),
          qtyBadge,
        ] else if (!interactiveQty)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: priceBlock),
              qtyBadge,
            ],
          )
        else if (stackPriceAndStepper) ...[
          priceBlock,
          const SizedBox(height: 8),
          stepper,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: priceBlock),
              stepper,
            ],
          ),
      ],
    );
  }
}

class _ReadOnlyQuantityBadge extends StatelessWidget {
  const _ReadOnlyQuantityBadge({required this.quantity});

  final int quantity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Text(
        '× $quantity',
        style: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}
