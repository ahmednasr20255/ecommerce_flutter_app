import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/banner_controller.dart';

/// Promo Slider widget that displays dynamic banners from Firestore
class TPromoSlider extends GetView<BannerController> {
  const TPromoSlider({
    super.key,
    this.autoPlay = true,
  });

  final bool autoPlay;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Obx(() {
      // Show loader while fetching banners
      if (controller.isLoading) {
        return Container(
          height: 180,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: colorScheme.surfaceContainerHighest,
          ),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      // Show error message if failed to load banners
      if (controller.errorMessage.isNotEmpty) {
        return Container(
          height: 180,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: colorScheme.errorContainer,
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  color: colorScheme.error,
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text(
                  'Failed to load banners',
                  style: TextStyle(
                    color: colorScheme.error,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: controller.refreshBanners,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        );
      }

      // Show empty state if no banners
      if (!controller.hasBanners) {
        return Container(
          height: 180,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: colorScheme.surfaceContainerHighest,
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_outlined,
                  color: colorScheme.onSurfaceVariant,
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text(
                  'No banners available',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      // Show banners carousel
      return Column(
        children: [
          CarouselSlider.builder(
            options: CarouselOptions(
              viewportFraction: 0.9,
              height: 180,
              enableInfiniteScroll: controller.bannerCount > 1,
              autoPlay: autoPlay && controller.bannerCount > 1,
              autoPlayInterval: const Duration(seconds: 4),
              enlargeCenterPage: true,
              onPageChanged: (index, reason) {
                // You can track current banner index if needed
              },
            ),
            itemCount: controller.bannerCount,
            itemBuilder: (context, index, realIndex) {
              final banner = controller.getBannerByIndex(index)!;
              return Builder(
                builder: (context) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => controller.navigateToBannerTarget(banner),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colorScheme.outlineVariant),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.shadow.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: CachedNetworkImage(
                          imageUrl: banner.imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 180,
                          placeholder: (context, url) => Container(
                            color: colorScheme.surfaceContainerHighest,
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: colorScheme.errorContainer,
                            child: Center(
                              child: Icon(
                                Icons.broken_image,
                                color: colorScheme.error,
                                size: 32,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          // Page indicators
          Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(controller.bannerCount, (index) {
              final bool isActive = controller.currentBannerIndex == index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                width: isActive ? 18 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isActive
                      ? colorScheme.primary
                      : colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              );
            }),
          )),
        ],
      );
    });
  }
}
