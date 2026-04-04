import 'package:flutter/material.dart';

import 't_detail_section_title.dart';

/// Truncates long copy with **Read more** / **Show less** toggle.
class TExpandableProductDescription extends StatefulWidget {
  const TExpandableProductDescription({
    super.key,
    required this.text,
    this.collapsedMaxLines = 3,
  });

  final String text;
  final int collapsedMaxLines;

  @override
  State<TExpandableProductDescription> createState() =>
      _TExpandableProductDescriptionState();
}

class _TExpandableProductDescriptionState
    extends State<TExpandableProductDescription> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TDetailSectionTitle(title: 'Description'),
        const SizedBox(height: 10),
        Text(
          widget.text,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.45,
            color: colorScheme.onSurface,
          ),
          maxLines: _expanded ? null : widget.collapsedMaxLines,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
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
      ],
    );
  }
}
