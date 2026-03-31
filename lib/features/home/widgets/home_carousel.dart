import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import 'banner_image.dart';

class THomeCarousel extends GetView<HomeController> {
  const THomeCarousel({
    super.key,
    required this.images,
    this.autoPlay = true,
  });

  final List<String> images;
  final bool autoPlay;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            viewportFraction: 0.9,
            height: 180,
            enableInfiniteScroll: true,
            autoPlay: autoPlay,
            autoPlayInterval: const Duration(seconds: 4),
            enlargeCenterPage: true,
            onPageChanged: (index, reason) => controller.onBannerChanged(index),
          ),
          items: images
              .map(
                (img) => Builder(
                  builder: (context) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: TBannerImage(image: img),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(images.length, (index) {
              final bool isActive = controller.currentBannerIndex.value == index;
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
          ),
        ),
      ],
    );
  }
}

