import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/layouts/grid_layout.dart';
import '../controllers/shop_controller.dart';
import '../widgets/brand_card.dart';
import '../widgets/search_widget.dart';

class StoreScreen extends GetView<ShopController> {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) {
        return [
          SliverAppBar(
            automaticallyImplyLeading: false,
            pinned: true,
            floating: false,
            expandedHeight: 430,
            backgroundColor: theme.scaffoldBackgroundColor,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Store',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      StoreSearchWidget(
                        hintText: 'Search products in store',
                        onChanged: controller.onSearchChanged,
                        onSubmitted: controller.onSearchChanged,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ];
      },
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        children: [
          Text(
            'Featured Brands',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Obx(() {
            final filteredBrands = controller.filteredBrands;
            if (filteredBrands.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'No brands found for "${controller.searchQuery.value}"',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            }
            return TGridLayout(
              itemCount: filteredBrands.length,
              mainAxisExtent: 102,
              itemBuilder: (_, index) {
                final brand = filteredBrands[index];
                return BrandCard(
                  brandName: brand['name'] as String,
                  productsCount: brand['products'] as int,
                  imagePath: brand['image'] as String,
                );
              },
            );
          }),
        ],
      ),
    );
  }
}
