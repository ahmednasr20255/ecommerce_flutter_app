import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import '../models/user_review_entry.dart';

/// Single review: avatar, [RatingBar], date, expandable text, optional store reply.
class TUserReviewCard extends StatefulWidget {
  const TUserReviewCard({
    super.key,
    required this.entry,
    this.collapsedMaxLines = 3,
  });

  final UserReviewEntry entry;
  final int collapsedMaxLines;

  @override
  State<TUserReviewCard> createState() => _TUserReviewCardState();
}

class _TUserReviewCardState extends State<TUserReviewCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final e = widget.entry;

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: colorScheme.primaryContainer,
                    backgroundImage: e.avatarAsset != null && e.avatarAsset!.isNotEmpty
                        ? AssetImage(e.avatarAsset!)
                        : null,
                    child: e.avatarAsset == null || e.avatarAsset!.isEmpty
                        ? Text(
                            e.userName.isNotEmpty ? e.userName[0].toUpperCase() : '?',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.userName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        RatingBarIndicator(
                          rating: e.rating,
                          itemCount: 5,
                          itemSize: 18,
                          unratedColor: colorScheme.onSurfaceVariant.withValues(alpha: 0.25),
                          itemBuilder: (context, _) => Icon(
                            Icons.star_rounded,
                            color: colorScheme.tertiary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          e.dateLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                e.comment,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                maxLines: _expanded ? null : widget.collapsedMaxLines,
                overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
              ),
              if (e.comment.length > 120)
                TextButton(
                  onPressed: () => setState(() => _expanded = !_expanded),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: colorScheme.primary,
                  ),
                  child: Text(
                    _expanded ? 'Show less' : 'Read more',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (e.companyReply != null && e.companyReply!.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.storefront_rounded,
                            size: 18,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Store response',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colorScheme.primary,
                            ),
                          ),
                          if (e.companyReplyDate != null) ...[
                            const Spacer(),
                            Text(
                              e.companyReplyDate!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        e.companyReply!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.35,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
