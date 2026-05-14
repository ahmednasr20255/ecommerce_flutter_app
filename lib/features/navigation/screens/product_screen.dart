import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/containers/t_primary_header_container.dart';
import '../../../common/widgets/headings/t_section_heading.dart';
import '../../../common/widgets/layouts/grid_layout.dart';
import '../../../common/widgets/products/product_card.dart';
import '../../../common/widgets/search/t_search_bar.dart';
import '../../cart/bindings/cart_binding.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../cart/models/cart_line_item.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/widgets/banner_slider_new.dart';
import '../../home/widgets/horizontal_categories.dart';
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
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: BannerSliderNew(),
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
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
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
              // Show loading indicator for products
              if (controller.isLoadingProducts.value) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              
              final filteredProducts = controller.filteredProducts;
              if (filteredProducts.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      controller.searchQuery.value.isEmpty 
                          ? 'No products available'
                          : 'No products found for "${controller.searchQuery.value}"',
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
                  final productData = product.toFirestore();
                  
                  // Safe price extraction logic (same as ProductDetailScreen)
                  double extractedPrice = 0;
                  if (productData['price'] != null) {
                    extractedPrice = (productData['price'] as num).toDouble();
                    debugPrint('=== HOME SCREEN PRICE EXTRACTION ===');
                    debugPrint('Product: ${product.title}');
                    debugPrint('Direct Price: $extractedPrice');
                  } else if (productData['variations'] is List &&
                      (productData['variations'] as List).isNotEmpty) {
                    final firstVariation = (productData['variations'] as List).first;
                    if (firstVariation is Map &&
                        firstVariation['price'] != null) {
                      extractedPrice = (firstVariation['price'] as num).toDouble();
                      debugPrint('=== HOME SCREEN PRICE EXTRACTION ===');
                      debugPrint('Product: ${product.title}');
                      debugPrint('Variation Price: $extractedPrice');
                      debugPrint('First Variation: $firstVariation');
                    }
                  }
                  
                  debugPrint('Final Extracted Price for ${product.title}: $extractedPrice');
                  debugPrint('Product MinPrice: ${product.minPrice}');
                  
                  return TProductCardVertical(
                    title: product.title,
                    brand: product.brand,
                    price: extractedPrice > 0 ? extractedPrice : product.minPrice,
                    image: product.images.isNotEmpty ? product.images.first : '',
                    discountText: '', // No discount info available in current ProductModel
                    productData: productData,
                    onTap: () => Get.to(
                      () => ProductDetailScreen.fromProduct(productData),
                    ),
                    onAddToCart: () =>
                        ProductScreen._addProductToCart(context, product),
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

  static void _addProductToCart(
      BuildContext context, ProductModel product) {
    if (!Get.isRegistered<CartController>()) {
      CartBinding().dependencies();
    }
    final cart = Get.find<CartController>();
    const size = 'M';
    const color = 'Black';
    final image = product.images.isNotEmpty ? product.images.first : '';
    final productData = product.toFirestore();
    
    // Safe price extraction logic (same as ProductDetailScreen)
    double extractedPrice = 0;
    if (productData['price'] != null) {
      extractedPrice = (productData['price'] as num).toDouble();
    } else if (productData['variations'] is List &&
        (productData['variations'] as List).isNotEmpty) {
      final firstVariation = (productData['variations'] as List).first;
      if (firstVariation is Map &&
          firstVariation['price'] != null) {
        extractedPrice = (firstVariation['price'] as num).toDouble();
      }
    }
    
    final id = '${product.title}|$size|$color|$image';
    cart.addOrIncrementLine(
      CartLineItem(
        id: id,
        image: image,
        brand: product.brand,
        title: product.title,
        size: size,
        color: color,
        unitPrice: extractedPrice > 0 ? extractedPrice : product.minPrice,
        quantity: 1,
      ),
    );
    Get.snackbar('Added to Cart', '${product.title} added to cart');
  }
}
