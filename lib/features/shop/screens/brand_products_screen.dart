import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/appbar/appbar.dart';
import '../../home/controllers/home_controller.dart';
import '../models/brand_model.dart';
import '../widgets/sortable_products.dart';
import '../../../data/models/product_model.dart';

/// Screen displaying products from a specific brand
class BrandProductsScreen extends StatelessWidget {
  const BrandProductsScreen({
    super.key,
    required this.brand,
  });

  final BrandModel brand;

  /// Filter products by brand name
  List<ProductModel> _getBrandProducts() {
    final homeController = Get.find<HomeController>();
    return homeController.products
        .where((product) => product.brand == brand.name)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final brandProducts = _getBrandProducts();

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: TAppBar(
        showBackArrow: true,
        title: Text(
          brand.name,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Column(
        children: [
          // Brand Info Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      backgroundImage: AssetImage(brand.logo),
                      onBackgroundImageError: (_, __) {},
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  brand.name,
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (brand.isVerified) ...[
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.verified_rounded,
                                  size: 24,
                                  color: colorScheme.primary,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${brand.productCount} Products',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (brand.description != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              brand.description!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Products Section
          Expanded(
            child: SortableProducts(
              products: brandProducts.map((p) => p.toFirestore()).toList(),
              title: brandProducts.isEmpty ? 'No Products Available' : null,
              showSortDropdown: brandProducts.isNotEmpty,
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
        ],
      ),
    );
  }
}
