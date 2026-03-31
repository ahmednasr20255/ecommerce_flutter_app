import 'package:flutter/material.dart';

import '../../../common/widgets/containers/t_primary_header_container.dart';
import '../../../common/widgets/search/t_search_bar.dart';
import '../../../common/widgets/headings/t_section_heading.dart';
import '../../home/widgets/horizontal_categories.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/widgets/home_carousel.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(HomeController());
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TPrimaryHeaderContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TSearchBar(
                  hintText: 'Search products, brands...',
                  readOnly: true,
                ),
                const SizedBox(height: 16),
                Text(
                  'Welcome Back!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Discover our latest products and offers.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onPrimary
                            .withValues(alpha: 0.85),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: const THomeCarousel(
              images: [
                'assets/images/banners/banner1.jpg',
                'assets/images/banners/banner2.jpg',
                'assets/images/banners/banner3.jpg',
              ],
            ),
          ),
          const SizedBox(height: 8),
          const TSectionHeading(
            title: 'Categories',
            buttonTitle: 'See All',
            onPressed: null,
            padding: EdgeInsets.symmetric(horizontal: 20),
          ),
          const SizedBox(height: 8),
          const THorizontalCategories(
            items: [
              CategoryItem(label: 'Shoes', icon: Icons.directions_walk_rounded),
              CategoryItem(label: 'Bags', icon: Icons.shopping_bag_rounded),
              CategoryItem(label: 'Watches', icon: Icons.watch_rounded),
              CategoryItem(label: 'Electronics', icon: Icons.devices_rounded),
              CategoryItem(label: 'Beauty', icon: Icons.brush_rounded),
              CategoryItem(label: 'Sports', icon: Icons.sports_soccer_rounded),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
