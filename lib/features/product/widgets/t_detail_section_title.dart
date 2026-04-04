import 'package:flutter/material.dart';

/// Section heading for product detail blocks.
class TDetailSectionTitle extends StatelessWidget {
  const TDetailSectionTitle({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.15,
          ),
    );
  }
}
