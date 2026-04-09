import 'package:flutter/material.dart';

/// Fixed bottom bar: single **Add to Cart** CTA (quantity is managed on [CartScreen] only).
class TProductDetailBottomBar extends StatelessWidget {
  const TProductDetailBottomBar({
    super.key,
    required this.onAddToCart,
    this.unitPrice,
  });

  final VoidCallback onAddToCart;
  final double? unitPrice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Material(
      elevation: 8,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.12),
      color: colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onAddToCart,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                unitPrice != null
                    ? 'Add to Cart · \$${unitPrice!.toStringAsFixed(0)}'
                    : 'Add to Cart',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
