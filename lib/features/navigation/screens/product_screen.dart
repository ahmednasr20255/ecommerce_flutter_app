import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/containers/t_primary_header_container.dart';
import '../../../common/widgets/headings/t_section_heading.dart';
import '../../../common/widgets/layouts/grid_layout.dart';
import '../../../common/widgets/products/product_card.dart';
import '../../../common/widgets/search/t_search_bar.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../cart/models/cart_line_item.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/controllers/banner_controller.dart';
import '../../home/widgets/horizontal_categories.dart';
import '../../home/widgets/promo_slider.dart';
import '../../product/screens/product_detail_screen.dart';
import '../../shop/screens/all_categories_screen.dart';
import '../../shop/screens/all_products_screen.dart';
import '../../shop/screens/subcategories_screen.dart';
import '../../../data/models/product_model.dart';

/// Main home tab: discovery, categories, and popular products grid.
class ProductScreen extends GetView<HomeController> {
  const ProductScreen({super.key});

  void _openAllProducts() {
    Get.to(() => const AllProductsScreen());
  }

  /// Build dynamic banners with debug safety
  Widget _buildDynamicBanners() {
    try {
      // Check if BannerController is available
      if (!Get.isRegistered<BannerController>()) {
        debugPrint('ERROR: BannerController not found in ProductScreen. Make sure HomeBinding is used.');
        // Fallback to empty container with error message
        return Container(
          height: 180,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.red.shade50,
            border: Border.all(color: Colors.red.shade200),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: Colors.red, size: 32),
                SizedBox(height: 8),
                Text('Banner system not available', style: TextStyle(color: Colors.red)),
                SizedBox(height: 4),
                Text('Please check HomeBinding', style: TextStyle(fontSize: 12, color: Colors.red)),
              ],
            ),
          ),
        );
      }

      // Return dynamic promo slider
      return const TPromoSlider();
    } catch (e) {
      debugPrint('ERROR building dynamic banners: $e');
      return Container(
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.grey.shade200,
        ),
        child: const Center(
          child: Icon(Icons.broken_image, color: Colors.grey, size: 32),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TPrimaryHeaderContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TSearchBar(
                  hintText: 'Search products',
                  onChanged: controller.onSearchChanged,
                ),
                const SizedBox(height: 16),
                Text(
                  'Welcome Back!',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Discover our latest products and offers.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onPrimary.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildDynamicBanners(),
          ),
          const SizedBox(height: 8),
          TSectionHeading(
            title: 'Categories',
            buttonTitle: 'See All',
            onPressed: () => Get.to(() => const AllCategoriesScreen()),
            padding: const EdgeInsets.symmetric(horizontal: 20),
          ),
          const SizedBox(height: 8),
          THorizontalCategories(
            items: [
              CategoryItem(
                label: 'Clothes',
                icon: Icons.checkroom_rounded,
                onTap: () => Get.to(
                  () => const SubcategoriesScreen(category: 'Clothes'),
                ),
              ),
              CategoryItem(
                label: 'Shoes',
                icon: Icons.directions_walk_rounded,
                onTap: () => Get.to(
                  () => const SubcategoriesScreen(category: 'Shoes'),
                ),
              ),
              CategoryItem(
                label: 'Accessories',
                icon: Icons.watch_rounded,
                onTap: () => Get.to(
                  () => const SubcategoriesScreen(category: 'Accessories'),
                ),
              ),
              CategoryItem(
                label: 'Electronics',
                icon: Icons.devices_rounded,
                onTap: () => Get.to(
                  () => const SubcategoriesScreen(category: 'Electronics'),
                ),
              ),
              CategoryItem(
                label: 'Beauty',
                icon: Icons.brush_rounded,
                onTap: () => Get.to(
                  () => const SubcategoriesScreen(category: 'Beauty'),
                ),
              ),
              CategoryItem(
                label: 'Sports',
                icon: Icons.sports_soccer_rounded,
                onTap: () => Get.to(
                  () => const SubcategoriesScreen(category: 'Sports'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const TSectionHeading(
            title: 'Popular Products',
            padding: EdgeInsets.symmetric(horizontal: 20),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _openAllProducts,
                child: Text(
                  'View All',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Obx(() {
              // Show loading state
              if (controller.isLoading) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          'Loading products...',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Show error state
              if (controller.errorMessage.isNotEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: colorScheme.error,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Failed to load products',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: controller.refreshProducts,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final filteredProducts = controller.filteredProducts;
              if (filteredProducts.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No products found for "${controller.searchQuery.value}"',
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              return TGridLayout(
                itemCount: filteredProducts.length,
                itemBuilder: (_, index) {
                  final product = filteredProducts[index];
                  return TProductCardVertical(
                    title: product.title,
                    brand: product.brand,
                    price: product.defaultVariation.price,
                    image: product.images.isNotEmpty ? product.images.first : '',
                    discountText: '', // ProductModel doesn't have discount field
                    productData: product.toMap(), // Convert to map for compatibility
                    onTap: () => Get.to(
                      () => ProductDetailScreen.fromProductModel(product),
                    ),
                    onAddToCart: () =>
                        ProductScreen._addProductModelToCart(context, product),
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

  /// Add ProductModel to cart (helper method)
  static void _addProductModelToCart(BuildContext context, ProductModel product) {
    try {
      // Get cart controller
      final cartController = Get.find<CartController>();
      
      // Create cart line item from ProductModel
      final cartItem = CartLineItem.fromProductModel(product);
      
      // Add to cart using correct method
      cartController.addOrIncrementLine(cartItem);
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product added to cart'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add product to cart: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
