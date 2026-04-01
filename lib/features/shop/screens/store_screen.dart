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
      length: 5,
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
                          onChanged: controller.onSearchChanged,
                          onSubmitted: controller.onSearchChanged,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              bottom: const TabBar(
                isScrollable: true,
                tabs: [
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
                category: 'Clothes',
                brandName: 'Clothes',
                showcaseImages: controller.showcaseFor('Clothes'),
                products: controller.productsFor('Clothes'),
                showcaseBrands: controller.brandsForCategory('Clothes'),
              ),
              CategoryTab(
                category: 'Electronics',
                brandName: 'Electronics',
                showcaseImages: controller.showcaseFor('Electronics'),
                products: controller.productsFor('Electronics'),
                showcaseBrands: controller.brandsForCategory('Electronics'),
              ),
              CategoryTab(
                category: 'Shoes',
                brandName: 'Shoes',
                showcaseImages: controller.showcaseFor('Shoes'),
                products: controller.productsFor('Shoes'),
                showcaseBrands: controller.brandsForCategory('Shoes'),
              ),
              CategoryTab(
                category: 'Beauty',
                brandName: 'Beauty',
                showcaseImages: controller.showcaseFor('Beauty'),
                products: controller.productsFor('Beauty'),
                showcaseBrands: controller.brandsForCategory('Beauty'),
              ),
              CategoryTab(
                category: 'Furniture',
                brandName: 'Furniture',
                showcaseImages: controller.showcaseFor('Furniture'),
                products: controller.productsFor('Furniture'),
                showcaseBrands: controller.brandsForCategory('Furniture'),
              ),
            ],
          );
        }),
      ),
    );
  }
}
