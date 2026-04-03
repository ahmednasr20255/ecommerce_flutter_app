import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../common/widgets/layouts/grid_layout.dart';
import '../../../common/widgets/products/product_card.dart';
import '../../product/screens/product_detail_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({
    super.key,
    required this.category,
  });

  final String category;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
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

  late final Future<List<Map<String, dynamic>>> _productsFuture =
      _loadProductsForCategory(widget.category);

  Future<List<Map<String, dynamic>>> _loadProductsForCategory(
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
            normalizedPath.contains('/images/products/$normalizedFolder/');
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
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Failed to load ${widget.category} products',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            );
          }

          final products = snapshot.data ?? const [];
          if (products.isEmpty) {
            return Center(
              child: Text(
                'No products found for ${widget.category}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(12),
            child: TGridLayout(
              itemCount: products.length,
              itemBuilder: (_, index) {
                final product = products[index];
                return TProductCardVertical(
                  title: product['title'] as String,
                  brand: product['brand'] as String,
                  price: product['price'] as double,
                  image: product['image'] as String,
                  discountText: product['discount'] as String,
                  productData: product,
                  onTap: () => Get.to(
                    () => ProductDetailScreen.fromProduct(product),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
