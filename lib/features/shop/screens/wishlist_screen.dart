import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/layouts/grid_layout.dart';
import '../../../common/widgets/products/product_card.dart';
import '../../product/screens/product_detail_screen.dart';
import '../../navigation/controllers/navigation_controller.dart';
import '../controllers/wishlist_controller.dart';

class WishlistScreen extends GetView<WishlistController> {
  const WishlistScreen({super.key});

  void _navigateToHome() {
    if (Get.isRegistered<NavigationController>()) {
      Get.find<NavigationController>().changeIndex(NavigationController.tabHome);
      return;
    }
    Get.offAllNamed('/menu');
  }

  /// Intercept Android back only while this tab is visible, or on standalone `/wishlist` route.
  bool _shouldInterceptSystemBack() {
    if (!Get.isRegistered<NavigationController>()) return true;
    return Get.find<NavigationController>().selectedIndex.value ==
        NavigationController.tabWishlist;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final scaffold = Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: _navigateToHome,
        ),
        title: Text(
          'Wishlist',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: false,
      ),
      body: Obx(() {
        final products = controller.favoriteProducts;
        if (products.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border_rounded,
                    size: 56,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No favorites yet',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the heart on a product to add it here.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: TGridLayout(
            itemCount: products.length,
            itemBuilder: (_, index) {
              final p = products[index];
              return TProductCardVertical(
                title: p['title'] as String? ?? '',
                brand: p['brand'] as String? ?? '',
                price: (p['price'] as num?)?.toDouble() ?? 0.0,
                image: (p['images'] as List?)?.isNotEmpty == true 
                    ? (p['images'] as List).first as String? ?? ''
                    : '',
                discountText: p['discount'] as String? ?? '',
                productData: p,
                onTap: () => Get.to(
                  () => ProductDetailScreen.fromProduct(p),
                ),
              );
            },
          ),
        );
      }),
    );

    return Obx(() {
      if (_shouldInterceptSystemBack()) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _navigateToHome();
          },
          child: scaffold,
        );
      }
      return scaffold;
    });
  }
}
