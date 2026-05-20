import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Displays a product image from network URL or local asset path.
class TProductImageContent extends StatelessWidget {
  const TProductImageContent({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.cover,
    this.placeholderIconSize = 48,
  });

  final String imagePath;
  final BoxFit fit;
  final double placeholderIconSize;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (imagePath.isEmpty) {
      return _placeholder(colorScheme);
    }

    if (imagePath.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: imagePath,
        fit: fit,
        errorWidget: (_, __, ___) => _placeholder(colorScheme),
      );
    }

    return Image.asset(
      imagePath,
      fit: fit,
      errorBuilder: (_, __, ___) => _placeholder(colorScheme),
    );
  }

  Widget _placeholder(ColorScheme colorScheme) {
    return ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: placeholderIconSize,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
