import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/products/product_card.dart';
import '../../product/screens/product_detail_screen.dart';
import '../models/product_sort_option.dart';

/// Reusable widget for displaying products in a sortable grid
class SortableProducts extends StatefulWidget {
  const SortableProducts({
    super.key,
    required this.products,
    this.title,
    this.showSortDropdown = true,
    this.padding,
    this.crossAxisCount = 2,
    this.childAspectRatio = 0.68,
    this.mainAxisSpacing = 12,
    this.crossAxisSpacing = 12,
  });

  final List<Map<String, dynamic>> products;
  final String? title;
  final bool showSortDropdown;
  final EdgeInsets? padding;
  final int crossAxisCount;
  final double childAspectRatio;
  final double mainAxisSpacing;
  final double crossAxisSpacing;

  @override
  State<SortableProducts> createState() => _SortableProductsState();
}

class _SortableProductsState extends State<SortableProducts> {
  ProductSortOption _sortOption = ProductSortOption.name;

  static int _discountPercent(Map<String, dynamic> p) {
    final d = p['discount'] as String? ?? '';
    final m = RegExp(r'(\d+)').firstMatch(d);
    if (m == null) return 0;
    return int.tryParse(m.group(1)!) ?? 0;
  }

  List<Map<String, dynamic>> _sortedProducts() {
    final base = List<Map<String, dynamic>>.from(widget.products);

    switch (_sortOption) {
      case ProductSortOption.name:
        base.sort(
          (a, b) => (a['title'] as String).compareTo(b['title'] as String),
        );
        break;
      case ProductSortOption.higherPrice:
        base.sort(
          (a, b) => ((b['price'] as num?)?.toDouble() ?? 0.0).compareTo((a['price'] as num?)?.toDouble() ?? 0.0),
        );
        break;
      case ProductSortOption.lowerPrice:
        base.sort(
          (a, b) => ((a['price'] as num?)?.toDouble() ?? 0.0).compareTo((b['price'] as num?)?.toDouble() ?? 0.0),
        );
        break;
      case ProductSortOption.sale:
        base.sort((a, b) {
          final da = _discountPercent(a);
          final db = _discountPercent(b);
          if (db != da) return db.compareTo(da);
          return (a['title'] as String).compareTo(b['title'] as String);
        });
        break;
      case ProductSortOption.newest:
        base.sort((a, b) {
          final ia = widget.products.indexOf(a);
          final ib = widget.products.indexOf(b);
          return ib.compareTo(ia);
        });
        break;
      case ProductSortOption.popularity:
        base.sort((a, b) {
          final da = _discountPercent(a);
          final db = _discountPercent(b);
          if (db != da) return db.compareTo(da);
          return ((a['price'] as num?)?.toDouble() ?? 0.0).compareTo((b['price'] as num?)?.toDouble() ?? 0.0);
        });
        break;
    }

    return base;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final hPad = (MediaQuery.sizeOf(context).width * 0.05).clamp(16.0, 24.0);
    final padding = widget.padding ?? EdgeInsets.fromLTRB(hPad, 12, hPad, 16 + bottom);
    final sortedProducts = _sortedProducts();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.title != null) ...[
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 8),
            child: Text(
              widget.title!,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
        if (widget.showSortDropdown) ...[
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, widget.title != null ? 4 : 12, hPad, 8),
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
                  value: _sortOption,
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
                    setState(() => _sortOption = v);
                  },
                ),
              ),
            ),
          ),
        ],
        Expanded(
          child: GridView.builder(
            padding: padding,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: widget.crossAxisCount,
              mainAxisSpacing: widget.mainAxisSpacing,
              crossAxisSpacing: widget.crossAxisSpacing,
              childAspectRatio: widget.childAspectRatio,
            ),
            itemCount: sortedProducts.length,
            itemBuilder: (context, index) {
              final p = sortedProducts[index];
              return ProductVerticalCard(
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
        ),
      ],
    );
  }
}
