import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/user_review_entry.dart';
import '../widgets/t_rating_progress_indicator.dart';
import '../widgets/t_user_review_card.dart';

class ProductReviewsScreen extends StatelessWidget {
  const ProductReviewsScreen({
    super.key,
    required this.productTitle,
    required this.averageRating,
    required this.totalReviewCount,
    required this.starCounts,
    required this.reviews,
  });

  final String productTitle;
  final double averageRating;
  final int totalReviewCount;

  /// Keys 5 → 1, values = number of reviews at that star level.
  final Map<int, int> starCounts;
  final List<UserReviewEntry> reviews;

  /// Base shape for the 5★→1★ bar chart; scaled to each product’s [totalReviewCount].
  static Map<int, int> sampleStarCounts() => const {
        5: 78,
        4: 28,
        3: 12,
        2: 6,
        1: 4,
      };

  /// Scales a base distribution so counts sum to [targetTotal] (for any product review count).
  static Map<int, int> scaleCountsToTotal(Map<int, int> base, int targetTotal) {
    final sum = base.values.fold<int>(0, (a, b) => a + b);
    if (sum <= 0 || targetTotal <= 0) {
      return {for (var s = 1; s <= 5; s++) s: 0};
    }
    final out = <int, int>{};
    var floorSum = 0;
    for (var s = 1; s <= 5; s++) {
      final v = ((base[s] ?? 0) / sum * targetTotal).floor();
      out[s] = v;
      floorSum += v;
    }
    var diff = targetTotal - floorSum;
    for (var s = 5; s >= 1 && diff > 0; s--) {
      out[s] = out[s]! + 1;
      diff--;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reviews',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              productTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color:
                    colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        averageRating.toStringAsFixed(1),
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colorScheme.primary,
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          'out of 5',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$totalReviewCount reviews',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  for (var stars = 5; stars >= 1; stars--)
                    TRatingProgressIndicator(
                      starLabel: stars,
                      count: starCounts[stars] ?? 0,
                      totalReviews: totalReviewCount,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Customer reviews',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            ...reviews.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TUserReviewCard(entry: e),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
