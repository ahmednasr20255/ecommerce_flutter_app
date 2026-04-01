import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/shop_controller.dart';
import '../widgets/search_widget.dart';
import '../widgets/category_tab.dart';

class StoreScreen extends GetView<ShopController> {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 6,
      child: NestedScrollView(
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
                          hintText: 'Search brands in store',
                          onChanged: (value) {
                            controller.onSearchChanged(value);
                          },
                          onSubmitted: (value) {
                            controller.onSearchChanged(value);
                            final tabController =
                                DefaultTabController.of(context);
                            final idx = controller.categoryIndexForBrand(value);
                            if (idx != null && idx != tabController.index) {
                              tabController.animateTo(idx);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              bottom: const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'All'),
                  Tab(text: 'Clothes'),
                  Tab(text: 'Electronics'),
                  Tab(text: 'Shoes'),
                  Tab(text: 'Beauty'),
                  Tab(text: 'Furniture'),
                ],
              ),
            ),
          ];
        },
        body: Obx(() {
          return TabBarView(
            children: [
              CategoryTab(
                category: 'All',
                brandName: 'All',
                showcaseImages: const [],
                products: controller.filteredProductsFor('All'),
                showcaseBrands: controller.brandsForCategory('All'),
              ),
              CategoryTab(
                category: 'Clothes',
                brandName: 'Clothes',
                showcaseImages: controller.showcaseFor('Clothes'),
                products: controller.filteredProductsFor('Clothes'),
                showcaseBrands: controller.brandsForCategory('Clothes'),
              ),
              CategoryTab(
                category: 'Electronics',
                brandName: 'Electronics',
                showcaseImages: controller.showcaseFor('Electronics'),
                products: controller.filteredProductsFor('Electronics'),
                showcaseBrands: controller.brandsForCategory('Electronics'),
              ),
              CategoryTab(
                category: 'Shoes',
                brandName: 'Shoes',
                showcaseImages: controller.showcaseFor('Shoes'),
                products: controller.filteredProductsFor('Shoes'),
                showcaseBrands: controller.brandsForCategory('Shoes'),
              ),
              CategoryTab(
                category: 'Beauty',
                brandName: 'Beauty',
                showcaseImages: controller.showcaseFor('Beauty'),
                products: controller.filteredProductsFor('Beauty'),
                showcaseBrands: controller.brandsForCategory('Beauty'),
              ),
              CategoryTab(
                category: 'Furniture',
                brandName: 'Furniture',
                showcaseImages: controller.showcaseFor('Furniture'),
                products: controller.filteredProductsFor('Furniture'),
                showcaseBrands: controller.brandsForCategory('Furniture'),
              ),
            ],
          );
        }),
      ),
    );
  }
}
