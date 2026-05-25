import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/appbar/appbar.dart';
import '../../../common/widgets/images/t_vertical_image_text.dart';
import '../controllers/category_controller.dart';
import 'subcategories_screen.dart';

/// Horizontal list of every shop category; tap opens that category’s products.
class AllCategoriesScreen extends StatelessWidget {
  const AllCategoriesScreen({super.key});

  static const String _bannerAsset = 'assets/images/banners/banner3.jpg';

  static const Map<String, IconData> _icons = {
    'Clothes': Icons.checkroom_rounded,
    'Electronics': Icons.devices_rounded,
    'Shoes': Icons.directions_walk_rounded,
    'Accessories': Icons.watch_rounded,
    'Beauty': Icons.brush_rounded,
    'Sports': Icons.sports_soccer_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final categoryController = Get.find<CategoryController>();
    categoryController.getCategories();

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: TAppBar(
        showBackArrow: true,
        title: Text(
          'All categories',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 8,
                  child: Image.asset(
                    _bannerAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => ColoredBox(
                      color: colorScheme.surfaceContainerHigh,
                      child: Icon(
                        Icons.image_outlined,
                        size: 48,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'Shop by category',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Obx(() {
              if (categoryController.isLoading &&
                  !categoryController.hasCategories) {
                return const SizedBox(
                  height: 104,
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final categories = categoryController.sortedCategories
                  .map((cat) => cat.name)
                  .toList();

              if (categories.isEmpty) {
                return SizedBox(
                  height: 104,
                  child: Center(
                    child: Text(
                      categoryController.errorMessage.isNotEmpty
                          ? categoryController.errorMessage
                          : 'No categories available',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }

              return SizedBox(
                height: 104,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final name = categories[index];
                    final icon = _icons[name] ?? Icons.category_rounded;
                    return Padding(
                      padding: EdgeInsets.only(
                        right: index < categories.length - 1 ? 16 : 0,
                      ),
                      child: TVerticalImageText(
                        label: name,
                        icon: icon,
                        size: 64,
                        spacing: 10,
                        onTap: () => Get.to(
                          () => SubcategoriesScreen(category: name),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
            SizedBox(height: 24 + bottom),
          ],
        ),
      ),
    );
  }
}
