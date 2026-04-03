import 'package:flutter/material.dart';

/// Star rating row with an optional share action.
class TRatingAndShare extends StatelessWidget {
  const TRatingAndShare({
    super.key,
    required this.rating,
    this.maxStars = 5,
    this.reviewCount,
    this.onShare,
  });

  /// Typically 0–5.
  final double rating;
  final int maxStars;
  final int? reviewCount;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        ...List.generate(maxStars, (index) {
          final starValue = index + 1;
          final IconData icon;
          final Color color;
          if (rating >= starValue) {
            icon = Icons.star_rounded;
            color = colorScheme.tertiary;
          } else if (rating >= starValue - 0.5) {
            icon = Icons.star_half_rounded;
            color = colorScheme.tertiary;
          } else {
            icon = Icons.star_outline_rounded;
            color = colorScheme.onSurfaceVariant.withValues(alpha: 0.45);
          }
          return Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Icon(icon, size: 22, color: color),
          );
        }),
        const SizedBox(width: 8),
        Text(
          rating.toStringAsFixed(1),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (reviewCount != null) ...[
          Text(
            ' ($reviewCount)',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const Spacer(),
        IconButton.filledTonal(
          onPressed: onShare,
          icon: const Icon(Icons.share_rounded),
          tooltip: 'Share',
        ),
      ],
    );
  }
}
