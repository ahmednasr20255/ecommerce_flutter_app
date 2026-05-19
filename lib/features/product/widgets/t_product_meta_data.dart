import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../shop/controllers/variation_controller.dart';

/// Title, brand, pricing with optional strike-through, and variation stock line.
class TProductMetaData extends StatelessWidget {
  const TProductMetaData({
    super.key,
    required this.title,
    required this.brand,
    this.originalPriceMultiplier = 1.2,
    this.discountLabel,
  });

  final String title;
  final String brand;
  final double originalPriceMultiplier;
  final String? discountLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Flexible(
              child: Text(
                brand,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.verified_rounded,
              size: 20,
              color: colorScheme.primary,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _VariationPriceRow(
          originalPriceMultiplier: originalPriceMultiplier,
          discountLabel: discountLabel,
        ),
        const SizedBox(height: 14),
        const _VariationStockLine(),
      ],
    );
  }
}

class _VariationPriceRow extends StatelessWidget {
  const _VariationPriceRow({
    required this.originalPriceMultiplier,
    this.discountLabel,
  });

  final double originalPriceMultiplier;
  final String? discountLabel;

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<VariationController>()) {
      return const SizedBox.shrink();
    }

    final variationController = Get.find<VariationController>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Obx(() {
      final price = variationController.selectedPrice.value;
      final originalPrice = price * originalPriceMultiplier;
      final hasDiscount = originalPrice > price && originalPrice > 0;

      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 8,
        children: [
          Text(
            '\$${price.toStringAsFixed(0)}',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (hasDiscount) ...[
            Text(
              '\$${originalPrice.toStringAsFixed(0)}',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                decoration: TextDecoration.lineThrough,
                decorationColor: colorScheme.onSurfaceVariant,
              ),
            ),
            if (discountLabel != null && discountLabel!.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  discountLabel!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ],
      );
    });
  }
}

class _VariationStockLine extends StatelessWidget {
  const _VariationStockLine();

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<VariationController>()) {
      return const SizedBox.shrink();
    }

    final variationController = Get.find<VariationController>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Obx(() {
      final stock = variationController.selectedStock.value;
      final inStock = stock > 0;
      final label = inStock ? 'In Stock ($stock)' : 'Out of Stock';
      final statusColor =
          inStock ? const Color(0xFF2E7D32) : colorScheme.error;

      return Row(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 18,
            color: statusColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: statusColor,
              ),
            ),
          ),
        ],
      );
    });
  }
}
