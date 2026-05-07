import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../../../data/models/banner_model.dart';

/// Horizontal banner slider with dot indicators using HomeController
class BannerSliderNew extends StatelessWidget {
  const BannerSliderNew({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Obx(() {
      // Loading state
      if (controller.isLoadingBanners.value) {
        return Container(
          height: 200,
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }
      
      // Empty state
      if (controller.banners.isEmpty) {
        return Container(
          height: 200,
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_outlined,
                  size: 48,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  'No banners available',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      }
      
      // Banner slider
      return Column(
        children: [
          // Banner images
          SizedBox(
            height: 200,
            child: PageView.builder(
              controller: controller.pageController,
              onPageChanged: (index) {
                controller.currentBannerIndex.value = index;
                controller.currentIndex.value = index;
              },
              itemCount: controller.banners.length,
              itemBuilder: (context, index) {
                final banner = controller.banners[index];
                return _BannerItem(
                  banner: banner,
                  onTap: () => _navigateToBannerScreen(banner),
                );
              },
            ),
          ),
          
          // Dot indicators
          if (controller.banners.length > 1) ...[
            const SizedBox(height: 16),
            _DotIndicators(
              count: controller.banners.length,
              currentIndex: controller.currentBannerIndex.value,
            ),
          ],
        ],
      );
    });
  }
}

/// Individual banner item widget
class _BannerItem extends StatelessWidget {
  final BannerModel banner;
  final VoidCallback onTap;

  const _BannerItem({
    required this.banner,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: colorScheme.surfaceContainerHighest,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              banner.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: colorScheme.surfaceContainerHighest,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.broken_image,
                          size: 48,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Image not available',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Dot indicators widget
class _DotIndicators extends StatelessWidget {
  final int count;
  final int currentIndex;

  const _DotIndicators({
    required this.count,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index == currentIndex
                ? colorScheme.primary
                : colorScheme.primary.withValues(alpha: 0.3),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.3),
            ),
          ),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: index == currentIndex ? colorScheme.primary : Colors.transparent,
            ),
          ),
        );
      }),
    );
  }
}

void _navigateToBannerScreen(BannerModel banner) {
  // Navigate to banner details or products screen
  // This can be implemented based on banner.targetUrl or banner.targetScreen
  debugPrint('Banner tapped: ${banner.id} - ${banner.targetScreen}');
}
