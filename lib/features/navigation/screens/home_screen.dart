import 'package:flutter/material.dart';

import '../../../common/widgets/containers/t_primary_header_container.dart';
import '../../../common/widgets/search/t_search_bar.dart';
import '../../../common/widgets/headings/t_section_heading.dart';
import '../../../common/widgets/layouts/grid_layout.dart';
import '../../../common/widgets/products/product_card.dart';
import '../../home/screens/products_screen.dart';
import '../../home/widgets/horizontal_categories.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/widgets/home_carousel.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());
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
            child: THomeCarousel(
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
          THorizontalCategories(
            items: [
              CategoryItem(
                label: 'Clothes',
                icon: Icons.checkroom_rounded,
                onTap: () => Get.to(
                  () => const ProductsScreen(category: 'Clothes'),
                ),
              ),
              CategoryItem(
                label: 'Shoes',
                icon: Icons.directions_walk_rounded,
                onTap: () => Get.to(
                  () => const ProductsScreen(category: 'Shoes'),
                ),
              ),
              CategoryItem(
                label: 'Accessories',
                icon: Icons.watch_rounded,
                onTap: () => Get.to(
                  () => const ProductsScreen(category: 'Accessories'),
                ),
              ),
              CategoryItem(
                label: 'Electronics',
                icon: Icons.devices_rounded,
                onTap: () => Get.to(
                  () => const ProductsScreen(category: 'Electronics'),
                ),
              ),
              CategoryItem(
                label: 'Beauty',
                icon: Icons.brush_rounded,
                onTap: () => Get.to(
                  () => const ProductsScreen(category: 'Beauty'),
                ),
              ),
              CategoryItem(
                label: 'Sports',
                icon: Icons.sports_soccer_rounded,
                onTap: () => Get.to(
                  () => const ProductsScreen(category: 'Sports'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(
            () => TSectionHeading(
              title: '${controller.selectedCategory.value} Products',
              buttonTitle: 'View All',
              onPressed: null,
              padding: const EdgeInsets.symmetric(horizontal: 20),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Obx(() {
              final images = controller.currentCategoryImages;
              if (images.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No products available in ${controller.selectedCategory.value}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                );
              }
              return TGridLayout(
                itemCount: images.length,
                itemBuilder: (_, index) {
                  final image = images[index];
                  final folder =
                      controller.selectedCategory.value.toLowerCase();
                  return TProductCardVertical(
                    title: '${folder}_product_${index + 1}',
                    brand: '${controller.selectedCategory.value} Brand',
                    price: 20.0,
                    image: image,
                    discountText: '-10%',
                  );
                },
              );
            }),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
