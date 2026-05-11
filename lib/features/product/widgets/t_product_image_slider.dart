import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../shop/controllers/images_controller.dart';

/// Horizontal thumbnail strip for product images using ImagesController.
class TProductImageSlider extends StatelessWidget {
  const TProductImageSlider({
    super.key,
    this.height = 76,
    this.separatorWidth = 10,
  });

  final double height;
  final double separatorWidth;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GetBuilder<ImagesController>(
      builder: (controller) {
        final productImages = controller.productImages;
        final currentImage = controller.currentImage;
        
        if (productImages.isEmpty) {
          return const SizedBox.shrink();
        }

        return SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            itemCount: productImages.length,
            separatorBuilder: (_, __) => SizedBox(width: separatorWidth),
            itemBuilder: (context, index) {
              final imageUrl = productImages[index];
              final isSelected = imageUrl == currentImage;
              
              return GestureDetector(
                onTap: () {
                  debugPrint('=== THUMBNAIL TAP ===');
                  debugPrint('Tapped Image: $imageUrl');
                  debugPrint('Before selection - Current: ${controller.currentImage}');
                  
                  controller.selectImage(imageUrl);
                  
                  debugPrint('After selection - Current: ${controller.currentImage}');
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: height,
                  height: height,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      width: isSelected ? 2.2 : 1,
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.outlineVariant,
                    ),
                    color: colorScheme.surfaceContainerHighest,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: imageUrl.startsWith('http')
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.image_not_supported_outlined,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      )
                    : Image.asset(
                        imageUrl,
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
      },
    );
  }
}
