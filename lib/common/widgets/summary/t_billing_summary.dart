import 'package:flutter/material.dart';

/// Styled block: **Subtotal**, **Shipping**, **Tax**, **Total** — labels left, values right.
class TBillingSummary extends StatelessWidget {
  const TBillingSummary({
    super.key,
    required this.subtotal,
    required this.shippingFee,
    required this.tax,
    required this.total,
    this.currencySymbol = r'$',
    this.title,
  });

  final double subtotal;
  final double shippingFee;
  final double tax;
  final double total;
  final String currencySymbol;

  /// Optional heading above the rows.
  final String? title;

  String _fmt(double v) => '$currencySymbol${v.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Text(
                title!,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.1,
                ),
              ),
              const SizedBox(height: 14),
            ],
            _BillingLine(
              label: 'Subtotal',
              value: _fmt(subtotal),
              theme: theme,
              colorScheme: colorScheme,
            ),
            _BillingLine(
              label: 'Shipping fee',
              value: _fmt(shippingFee),
              theme: theme,
              colorScheme: colorScheme,
              muted: true,
            ),
            _BillingLine(
              label: 'Tax',
              value: _fmt(tax),
              theme: theme,
              colorScheme: colorScheme,
              muted: true,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Divider(
                height: 1,
                color: colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            _BillingLine(
              label: 'Total',
              value: _fmt(total),
              theme: theme,
              colorScheme: colorScheme,
              emphasize: true,
            ),
          ],
        ),
      ),
    );
  }
}


class _BillingLine extends StatelessWidget {
  const _BillingLine({
    required this.label,
    required this.value,
    required this.theme,
    required this.colorScheme,
    this.emphasize = false,
    this.muted = false,
  });

  final String label;
  final String value;
  final ThemeData theme;
  final ColorScheme colorScheme;
  final bool emphasize;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final labelStyle = emphasize
        ? theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: colorScheme.onSurface,
          )
        : theme.textTheme.bodyMedium?.copyWith(
            color: muted
                ? colorScheme.onSurfaceVariant
                : colorScheme.onSurface.withValues(alpha: 0.9),
            fontWeight: FontWeight.w500,
          );

    final valueStyle = emphasize
        ? theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: colorScheme.primary,
            fontFeatures: const [FontFeature.tabularFigures()],
          )
        : theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: muted
                ? colorScheme.onSurfaceVariant
                : colorScheme.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              label,
              style: labelStyle,
              textAlign: TextAlign.start,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: valueStyle,
            textAlign: TextAlign.end,
          ),
        ],
      ),
    );
  }
}
