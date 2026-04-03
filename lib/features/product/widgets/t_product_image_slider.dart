import 'package:flutter/material.dart';

/// Horizontal thumbnail strip for product images. Updates selection via [onImageSelected].
class TProductImageSlider extends StatelessWidget {
  const TProductImageSlider({
    super.key,
    required this.imagePaths,
    required this.selectedIndex,
    required this.onImageSelected,
    this.height = 76,
    this.separatorWidth = 10,
  });

  final List<String> imagePaths;
  final int selectedIndex;
  final ValueChanged<int> onImageSelected;
  final double height;
  final double separatorWidth;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (imagePaths.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: imagePaths.length,
        separatorBuilder: (_, __) => SizedBox(width: separatorWidth),
        itemBuilder: (context, index) {
          final selected = index == selectedIndex;
          return GestureDetector(
            onTap: () => onImageSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: height,
              height: height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  width: selected ? 2.2 : 1,
                  color: selected
                      ? colorScheme.primary
                      : colorScheme.outlineVariant,
                ),
                color: colorScheme.surfaceContainerHighest,
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                imagePaths[index],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.image_not_supported_outlined,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
