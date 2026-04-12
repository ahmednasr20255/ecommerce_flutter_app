import 'package:flutter/material.dart';

import '../../../common/widgets/appbar/appbar.dart';
import '../../home/controllers/home_controller.dart';
import '../widgets/sortable_products.dart';

/// Full catalog in a sortable two-column grid.
class AllProductsScreen extends StatelessWidget {
  const AllProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: TAppBar(
        showBackArrow: true,
        title: Text(
          'All Products',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: const SortableProducts(
        products: HomeController.allProducts,
      ),
    );
  }
}
