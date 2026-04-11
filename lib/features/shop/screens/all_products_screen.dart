import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/appbar/appbar.dart';
import '../../../common/widgets/products/product_card.dart';
import '../../home/controllers/home_controller.dart';
import '../../product/screens/product_detail_screen.dart';
import '../models/product_sort_option.dart';

/// Full catalog in a sortable two-column grid.
class AllProductsScreen extends StatefulWidget {
  const AllProductsScreen({super.key});

  @override
  State<AllProductsScreen> createState() => _AllProductsScreenState();
}

class _AllProductsScreenState extends State<AllProductsScreen> {
  ProductSortOption _sort = ProductSortOption.name;

  static int _discountPercent(Map<String, dynamic> p) {
    final d = p['discount'] as String? ?? '';
    final m = RegExp(r'(\d+)').firstMatch(d);
    if (m == null) return 0;
    return int.tryParse(m.group(1)!) ?? 0;
  }

  List<Map<String, dynamic>> _sortedCatalog() {
    const originals = HomeController.allProducts;
    final base = List<Map<String, dynamic>>.from(originals);

    if (_sort == ProductSortOption.name) {
      base.sort(
        (a, b) => (a['title'] as String).compareTo(b['title'] as String),
      );
    } else if (_sort == ProductSortOption.higherPrice) {
      base.sort(
        (a, b) => (b['price'] as double).compareTo(a['price'] as double),
      );
    } else if (_sort == ProductSortOption.lowerPrice) {
      base.sort(
        (a, b) => (a['price'] as double).compareTo(b['price'] as double),
      );
    } else if (_sort == ProductSortOption.sale) {
      base.sort((a, b) {
        final da = _discountPercent(a);
        final db = _discountPercent(b);
        if (db != da) return db.compareTo(da);
        return (a['title'] as String).compareTo(b['title'] as String);
      });
    } else if (_sort == ProductSortOption.newest) {
      base.sort((a, b) {
        final ia = originals.indexOf(a);
        final ib = originals.indexOf(b);
        return ib.compareTo(ia);
      });
    } else if (_sort == ProductSortOption.popularity) {
      base.sort((a, b) {
        final da = _discountPercent(a);
        final db = _discountPercent(b);
        if (db != da) return db.compareTo(da);
        return (a['price'] as double).compareTo(b['price'] as double);
      });
    }

    return base;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final hPad = (MediaQuery.sizeOf(context).width * 0.05).clamp(16.0, 24.0);
    final products = _sortedCatalog();

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: TAppBar(
        showBackArrow: true,
        title: Text(
          'All Products',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 8),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Sort by',
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.65),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.65),
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<ProductSortOption>(
                  isExpanded: true,
                  value: _sort,
                  borderRadius: BorderRadius.circular(14),
                  items: ProductSortOption.values
                      .map(
                        (o) => DropdownMenuItem<ProductSortOption>(
                          value: o,
                          child: Text(o.menuLabel),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _sort = v);
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 16 + bottom),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.68,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final p = products[index];
                return ProductVerticalCard(
                  title: p['title'] as String,
                  brand: p['brand'] as String,
                  price: p['price'] as double,
                  image: p['image'] as String,
                  discountText: p['discount'] as String? ?? '',
                  productData: p,
                  onTap: () => Get.to(
                    () => ProductDetailScreen.fromProduct(p),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
