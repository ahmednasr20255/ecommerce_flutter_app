import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/layouts/grid_layout.dart';
import '../../../common/widgets/products/product_card.dart';
import '../../product/screens/product_detail_screen.dart';
import '../models/brand_model.dart';
import '../screens/all_brands_screen.dart';
import 'brand_card.dart';

class CategoryTab extends StatelessWidget {
  const CategoryTab({
    super.key,
    required this.category,
    required this.brandName,
    required this.showcaseImages,
    required this.products,
    required this.showcaseBrands,
  });

  final String category;
  final String brandName;
  final List<String> showcaseImages;
  final List<Map<String, dynamic>> products;
  final List<Map<String, dynamic>> showcaseBrands;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primaryBrandName = showcaseBrands.isNotEmpty
        ? (showcaseBrands.first['name'] as String)
        : brandName;
    final Set<String> selectedBrandNames = {
      for (final b in showcaseBrands) (b['name'] as String)
    }.map((e) => e.toLowerCase()).toSet();
    final List<String> filteredShowcaseImages = products
        .where((p) =>
            selectedBrandNames.isEmpty ||
            selectedBrandNames.contains((p['brand'] as String).toLowerCase()))
        .map((p) => p['image'] as String)
        .toList();
    final List<String> effectiveShowcase =
        filteredShowcaseImages.isNotEmpty ? filteredShowcaseImages : showcaseImages;

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Featured Brands',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton(
              onPressed: () => Get.to(() => const AllBrandsScreen()),
              child: Text(
                'See All',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (showcaseBrands.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text(
                'No brands available',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          TGridLayout(
            itemCount: showcaseBrands.length,
            mainAxisExtent: 102,
            itemBuilder: (_, index) {
              final b = showcaseBrands[index];
              final brand = BrandModel(
                id: b['id'] as String? ?? index.toString(),
                name: b['name'] as String,
                logo: b['image'] as String,
                productCount: b['products'] as int? ?? 0,
                isVerified: b['isVerified'] as bool? ?? true,
              );
              return BrandCard(
                brand: brand,
              );
            },
          ),
        const SizedBox(height: 8),
        Text(
          '$primaryBrandName Showcase',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(effectiveShowcase.length, (index) {
            final img = effectiveShowcase[index];
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: index == effectiveShowcase.length - 1 ? 0 : 8),
                height: 64,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  img,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.image_not_supported_outlined,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        Text(
          '$category Products',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        if (products.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No products available in $category',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          )
        else
          TGridLayout(
            itemCount: products.length,
            itemBuilder: (_, index) {
              final p = products[index];
              
              // Safe price extraction logic (same as ProductDetailScreen)
              double extractedPrice = 0;
              if (p['price'] != null) {
                extractedPrice = (p['price'] as num).toDouble();
              } else if (p['variations'] is List &&
                  (p['variations'] as List).isNotEmpty) {
                final firstVariation = (p['variations'] as List).first;
                if (firstVariation is Map &&
                    firstVariation['price'] != null) {
                  extractedPrice = (firstVariation['price'] as num).toDouble();
                }
              }
              
              return TProductCardVertical(
                title: p['title'] as String,
                brand: p['brand'] as String,
                price: extractedPrice,
                image: p['image'] as String,
                discountText: p['discount'] as String,
                productData: p,
                onTap: () => Get.to(
                  () => ProductDetailScreen.fromProduct(p),
                ),
              );
            },
          ),
      ],
    );
  }
}
