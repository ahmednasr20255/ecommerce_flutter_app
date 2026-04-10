import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/order_model.dart';

/// Tappable order summary: previews, id, item count, total, status + date.
class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
  });

  final OrderModel order;
  final VoidCallback onTap;

  static final DateFormat _dateFmt = DateFormat.yMMMd();

  static List<String> _distinctPreviewImages(OrderModel order, int maxCount) {
    final seen = <String>{};
    final out = <String>[];
    for (final item in order.cartItems) {
      if (seen.add(item.image)) out.add(item.image);
      if (out.length >= maxCount) break;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final statusStyle = _statusVisual('Placed', colorScheme);
    final dateLabel = _dateFmt.format(order.date);
    final previews = _distinctPreviewImages(order, 4);
    const thumbSize = 44.0;
    const overlap = 16.0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.65),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: statusStyle.background,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: statusStyle.border),
                          ),
                          child: Text(
                            'Placed',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: statusStyle.foreground,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        dateLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
                if (previews.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: thumbSize,
                    width: thumbSize + (previews.length - 1) * (thumbSize - overlap),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (var i = 0; i < previews.length; i++)
                          Positioned(
                            left: i * (thumbSize - overlap),
                            child: _PreviewThumb(
                              assetPath: previews[i],
                              size: thumbSize,
                              borderColor: colorScheme.surface,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  '#${order.id}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        '${order.itemCount} item${order.itemCount == 1 ? '' : 's'}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      r'$' + order.grandTotal.toStringAsFixed(2),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.primary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewThumb extends StatelessWidget {
  const _PreviewThumb({
    required this.assetPath,
    required this.size,
    required this.borderColor,
  });

  final String assetPath;
  final double size;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipOval(
        child: ColoredBox(
          color: colorScheme.surfaceContainerHigh.withValues(alpha: 0.65),
          child: Image.asset(
            assetPath,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Icon(
              Icons.image_not_supported_outlined,
              size: size * 0.38,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusVisual {
  const _StatusVisual({
    required this.background,
    required this.border,
    required this.foreground,
  });

  final Color background;
  final Color border;
  final Color foreground;
}

_StatusVisual _statusVisual(String status, ColorScheme scheme) {
  final s = status.toLowerCase();
  if (s.contains('delivered')) {
    return _StatusVisual(
      background: scheme.primaryContainer.withValues(alpha: 0.55),
      border: scheme.primary.withValues(alpha: 0.35),
      foreground: scheme.onPrimaryContainer,
    );
  }
  if (s.contains('ship') || s.contains('transit')) {
    return _StatusVisual(
      background: scheme.secondaryContainer.withValues(alpha: 0.55),
      border: scheme.outlineVariant,
      foreground: scheme.onSecondaryContainer,
    );
  }
  if (s.contains('cancel')) {
    return _StatusVisual(
      background: scheme.errorContainer.withValues(alpha: 0.45),
      border: scheme.error.withValues(alpha: 0.25),
      foreground: scheme.onErrorContainer,
    );
  }
  return _StatusVisual(
    background: scheme.surfaceContainerHigh.withValues(alpha: 0.85),
    border: scheme.outlineVariant,
    foreground: scheme.onSurfaceVariant,
  );
}
