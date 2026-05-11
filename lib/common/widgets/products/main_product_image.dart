import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../features/shop/controllers/images_controller.dart';

/// Reusable main product image widget
class MainProductImage extends StatelessWidget {
  const MainProductImage({
    super.key,
    this.height = 300,
    this.width = double.infinity,
    this.borderRadius = 12,
    this.fit = BoxFit.contain,
    this.onTap,
  });

  final double height;
  final double width;
  final double borderRadius;
  final BoxFit fit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Obx(() {
            final currentImage = Get.find<ImagesController>().currentImage;
            
            debugPrint('=== MAIN PRODUCT IMAGE UPDATE ===');
            debugPrint('Current Image: $currentImage');
            debugPrint('Is Empty: ${currentImage.isEmpty}');
            debugPrint('Starts with HTTP: ${currentImage.startsWith('http')}');
            
            return currentImage.isEmpty
                ? Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 48,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : currentImage.startsWith('http')
                    ? Image.network(
                        currentImage,
                        fit: fit,
                        errorBuilder: (_, __, ___) {
                          return Container(
                            color: colorScheme.surfaceContainerHighest,
                            child: Center(
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                size: 48,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          );
                        },
                      )
                    : Image.asset(
                        currentImage,
                        fit: fit,
                        errorBuilder: (_, error, stack) {
                          debugPrint('=== IMAGE.ASSET ERROR ===');
                          debugPrint('Error: $error');
                          debugPrint('Stack: $stack');
                          debugPrint('Image Path: $currentImage');
                          
                          return Container(
                            color: colorScheme.surfaceContainerHighest,
                            child: Center(
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                size: 48,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          );
                        },
                      );
          }),
        ),
      ),
    );
  }
}
