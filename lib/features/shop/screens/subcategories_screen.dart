import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../common/widgets/appbar/appbar.dart';
import '../../../common/widgets/products/horizontal_product_card.dart';
import '../../cart/bindings/cart_binding.dart';
import '../../home/controllers/home_controller.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../cart/models/cart_line_item.dart';
import '../../product/screens/product_detail_screen.dart';

/// Category listing: promo banner + horizontal [HorizontalProductCard] rail.
///
/// Use [showAllProducts] to list every item from [HomeController.allProducts] (e.g. Home → View All).
class SubcategoriesScreen extends StatefulWidget {
  const SubcategoriesScreen({
    super.key,
    this.category,
    this.showAllProducts = false,
  });

  /// Ignored when [showAllProducts] is true.
  final String? category;

  /// When true, shows [HomeController.allProducts] in the horizontal rail.
  final bool showAllProducts;

  @override
  State<SubcategoriesScreen> createState() => _SubcategoriesScreenState();
}

class _SubcategoriesScreenState extends State<SubcategoriesScreen> {
  static const Map<String, String> _categoryFolders = {
    'Clothes': 'clothes',
    'Shoes': 'shoes',
    'Accessories': 'accessories',
    'Electronics': 'electronics',
    'Beauty': 'Beauty',
    'Sports': 'sports',
  };

  static const Map<String, List<Map<String, dynamic>>> _categoryTemplates = {
    'Clothes': [
      {
        'title': 'Blue T-Shirt',
        'brand': 'Fashion Co.',
        'price': 25.0,
        'discount': '-20%',
      },
      {
        'title': 'Red Dress',
        'brand': 'Fashion Co.',
        'price': 50.0,
        'discount': '-15%',
      },
    ],
    'Shoes': [
      {
        'title': 'Sneakers',
        'brand': 'Sneaker Brand',
        'price': 80.0,
        'discount': '-30%',
      },
    ],
    'Accessories': [
      {
        'title': 'Leather Belt',
        'brand': 'Classic Gear',
        'price': 30.0,
        'discount': '-10%',
      },
    ],
    'Electronics': [
      {
        'title': 'Bluetooth Headset',
        'brand': 'SoundMax',
        'price': 95.0,
        'discount': '-18%',
      },
    ],
    'Beauty': [
      {
        'title': 'Skin Care Set',
        'brand': 'Pure Glow',
        'price': 42.0,
        'discount': '-12%',
      },
    ],
    'Sports': [
      {
        'title': 'Training Shorts',
        'brand': 'Active Pro',
        'price': 35.0,
        'discount': '-22%',
      },
    ],
  };

  static const Map<String, List<String>> _fallbackCategoryImages = {
    'Clothes': [
      'assets/images/products/clothes/clothes_1.png',
      'assets/images/products/clothes/clothes_2.png',
    ],
    'Shoes': [
      'assets/images/products/shoes/shoes_1.png',
    ],
    'Accessories': [
      'assets/images/products/accessories/accessories_1.png',
    ],
    'Electronics': [
      'assets/images/products/electronics/electronics_1.png',
    ],
    'Beauty': [
      'assets/images/products/Beauty/beauty_1.png',
    ],
    'Sports': [
      'assets/images/products/sports/sports_1.png',
    ],
  };

  static const String _bannerAsset = 'assets/images/banners/banner1.jpg';

  late final Future<List<Map<String, dynamic>>> _productsFuture =
      widget.showAllProducts
          ? Future.value(
              Get.find<HomeController>().products.map((p) => p.toFirestore()).toList(),
            )
          : _loadProductsForCategory(widget.category ?? 'Clothes');

  static Future<List<Map<String, dynamic>>> _loadProductsForCategory(
    String category,
  ) async {
    final folder = _categoryFolders[category] ?? category.toLowerCase();
    final normalizedFolder = folder.toLowerCase();
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets();
    final imagePathsFromManifest = assets.where(
      (path) {
        final normalizedPath = path.toLowerCase();
        return normalizedPath.endsWith('.png') &&
            normalizedPath
                .contains('assets/images/products/$normalizedFolder/');
      },
    ).toList()
      ..sort();
    final imagePaths = imagePathsFromManifest.isNotEmpty
        ? imagePathsFromManifest
        : (_fallbackCategoryImages[category] ?? const []);

    final templates = _categoryTemplates[category] ?? const [];

    return List<Map<String, dynamic>>.generate(imagePaths.length, (index) {
      final template = index < templates.length ? templates[index] : null;
      return {
        'title': template?['title'] ?? '$category Product ${index + 1}',
        'brand': template?['brand'] ?? '$category Brand',
        'price': template?['price'] ?? 20.0 + (index * 5),
        'image': imagePaths[index],
        'discount': template?['discount'] ?? '-10%',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = (width - 40).clamp(280.0, 360.0);
    final bottom = MediaQuery.paddingOf(context).bottom;

    final titleText =
        widget.showAllProducts ? 'All products' : (widget.category ?? 'Clothes');

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: TAppBar(
        showBackArrow: true,
        title: Text(
          titleText,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  widget.showAllProducts
                      ? 'Failed to load products'
                      : 'Failed to load ${widget.category ?? 'Clothes'} products',
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final products = snapshot.data ?? const [];

          return SingleChildScrollView(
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
                    products.isEmpty
                        ? 'No products yet'
                        : widget.showAllProducts
                            ? 'Browse all items'
                            : 'Products in ${widget.category ?? 'Clothes'}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (products.isEmpty)
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottom),
                    child: Text(
                      widget.showAllProducts
                          ? 'No products available.'
                          : 'No products found for ${widget.category ?? 'Clothes'}.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 154,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final p = products[index];
                        final discount = p['discount'] as String? ?? '';
                        return Padding(
                          padding: EdgeInsets.only(
                            right: index < products.length - 1 ? 12 : 0,
                          ),
                          child: SizedBox(
                            width: cardWidth,
                            child: HorizontalProductCard(
                              title: p['title'] as String,
                              brand: p['brand'] as String,
                              price: () {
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
                                return extractedPrice;
                              }(),
                              image: p['image'] as String,
                              saleBadgeText:
                                  discount.isEmpty ? 'SALE' : discount,
                              showSaleBadge: discount.isNotEmpty,
                              productData: p,
                              onTap: () => Get.to(
                                () => ProductDetailScreen.fromProduct(p),
                              ),
                              onAddToCart: () => _addToCartFromMap(p),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                SizedBox(height: 24 + bottom),
              ],
            ),
          );
        },
      ),
    );
  }

  void _addToCartFromMap(Map<String, dynamic> p) {
    if (!Get.isRegistered<CartController>()) {
      CartBinding().dependencies();
    }
    final cart = Get.find<CartController>();
    final title = p['title'] as String;
    final image = p['image'] as String;
    final brand = p['brand'] as String;
    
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
    
    const size = 'M';
    const color = 'Black';
    final id = '$title|$size|$color|$image';
    cart.addOrIncrementLine(
      CartLineItem(
        id: id,
        image: image,
        brand: brand,
        title: title,
        size: size,
        color: color,
        unitPrice: extractedPrice,
        quantity: 1,
      ),
    );
    final ctx = Get.context;
    if (ctx != null && ctx.mounted) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text('Added "$title" to cart'),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }
}
