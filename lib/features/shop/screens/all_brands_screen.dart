import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/appbar/appbar.dart';
import '../models/brand_model.dart';
import '../widgets/brand_card.dart';
import 'brand_products_screen.dart';

/// Screen displaying all brands in a grid layout
class AllBrandsScreen extends StatelessWidget {
  const AllBrandsScreen({super.key});

  // Brand data matching ShopController brands
  static const List<BrandModel> _sampleBrands = [
    BrandModel(
      id: '1',
      name: 'Nike',
      logo: 'assets/images/products/shoes/shoes_1.png',
      description: 'Just Do It - Athletic footwear and apparel',
      isVerified: true,
      productCount: 256,
    ),
    BrandModel(
      id: '2',
      name: 'Zara',
      logo: 'assets/images/products/clothes/clothes_1.png',
      description: 'Fast fashion for the modern lifestyle',
      isVerified: true,
      productCount: 180,
    ),
    BrandModel(
      id: '3',
      name: 'Apple',
      logo: 'assets/images/products/electronics/electronics_1.png',
      description: 'Think Different - Premium electronics',
      isVerified: true,
      productCount: 120,
    ),
    BrandModel(
      id: '4',
      name: 'Sephora',
      logo: 'assets/images/products/Beauty/beauty_1.png',
      description: 'Beauty unlimited - Cosmetics and skincare',
      isVerified: true,
      productCount: 95,
    ),
    BrandModel(
      id: '5',
      name: 'H&M',
      logo: 'assets/images/products/clothes/clothes_2.png',
      description: 'Fashion and quality at the best price',
      isVerified: true,
      productCount: 210,
    ),
    BrandModel(
      id: '6',
      name: 'Adidas',
      logo: 'assets/images/products/sports/sports_1.png',
      description: 'Impossible is Nothing - Sportswear giant',
      isVerified: true,
      productCount: 170,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final hPad = (MediaQuery.sizeOf(context).width * 0.05).clamp(16.0, 24.0);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: TAppBar(
        showBackArrow: true,
        title: Text(
          'Brands',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: GridView.builder(
        padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 16 + bottom),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        itemCount: _sampleBrands.length,
        itemBuilder: (context, index) {
          final brand = _sampleBrands[index];
          return BrandCard(
            brand: brand,
            isVertical: true,
            onTap: () => Get.to(
              () => BrandProductsScreen(brand: brand),
            ),
          );
        },
      ),
    );
  }
}
