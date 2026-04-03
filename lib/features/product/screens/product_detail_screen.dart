import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../shop/controllers/wishlist_controller.dart';
import '../widgets/t_product_image_slider.dart';
import '../widgets/t_product_meta_data.dart';
import '../widgets/t_rating_and_share.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.title,
    required this.brand,
    required this.price,
    required this.originalPrice,
    required this.images,
    this.discountLabel,
    this.stockStatus = 'In stock',
    this.rating = 4.5,
    this.reviewCount = 128,
    this.productData,
  });

  final String title;
  final String brand;
  final double price;
  final double originalPrice;
  final List<String> images;
  final String? discountLabel;
  final String stockStatus;
  final double rating;
  final int? reviewCount;
  final Map<String, dynamic>? productData;

  /// Builds detail view from a catalog `product` map (`title`, `brand`, `price`, `image`, `discount`, etc.).
  factory ProductDetailScreen.fromProduct(Map<String, dynamic> product) {
    final image = product['image'] as String;
    final discount = product['discount'] as String? ?? '';
    return ProductDetailScreen(
      title: product['title'] as String,
      brand: product['brand'] as String,
      price: product['price'] as double,
      originalPrice: _originalPriceFromDiscount(
        product['price'] as double,
        discount,
      ),
      images: [image],
      discountLabel: discount.isEmpty ? null : discount,
      productData: product,
    );
  }

  static double _originalPriceFromDiscount(double salePrice, String discountText) {
    final match = RegExp(r'(\d+)').firstMatch(discountText);
    if (match == null) return salePrice * 1.25;
    final pct = int.tryParse(match.group(1)!) ?? 0;
    if (pct <= 0 || pct >= 100) return salePrice * 1.25;
    return salePrice / (1 - pct / 100);
  }

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late int _selectedIndex;

  List<String> get _images =>
      widget.images.isNotEmpty ? widget.images : ['assets/images/products/clothes/clothes_1.png'];

  @override
  void initState() {
    super.initState();
    _selectedIndex = 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final topInset = MediaQuery.viewPaddingOf(context).top;
    const heroHeight = 360.0;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: heroHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned.fill(
                    child: ColoredBox(
                      color: colorScheme.surfaceContainerHighest,
                      child: Image.asset(
                        _images[_selectedIndex.clamp(0, _images.length - 1)],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.image_not_supported_outlined,
                          size: 64,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: topInset + 8,
                    left: 8,
                    child: _CircleIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onPressed: () => Get.back(),
                    ),
                  ),
                  Positioned(
                    top: topInset + 8,
                    right: 8,
                    child: _FavoriteOverlayButton(productData: widget.productData),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: _images.length > 1
                  ? TProductImageSlider(
                      imagePaths: _images,
                      selectedIndex: _selectedIndex,
                      onImageSelected: (i) => setState(() => _selectedIndex = i),
                    )
                  : const SizedBox.shrink(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TRatingAndShare(
                    rating: widget.rating,
                    reviewCount: widget.reviewCount,
                    onShare: () {},
                  ),
                  const SizedBox(height: 20),
                  TProductMetaData(
                    title: widget.title,
                    brand: widget.brand,
                    price: widget.price,
                    originalPrice: widget.originalPrice,
                    stockStatus: widget.stockStatus,
                    discountLabel: widget.discountLabel,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.surface.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        color: colorScheme.onSurface,
      ),
    );
  }
}

class _FavoriteOverlayButton extends StatelessWidget {
  const _FavoriteOverlayButton({this.productData});

  final Map<String, dynamic>? productData;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (productData != null && Get.isRegistered<WishlistController>()) {
      final data = productData!;
      return Obx(() {
        final wc = Get.find<WishlistController>();
        final fav = wc.isFavorite(data);
        return Material(
          color: colorScheme.surface.withValues(alpha: 0.92),
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: IconButton(
            onPressed: () => wc.toggleFavorite(data),
            icon: Icon(
              fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: fav ? colorScheme.error : colorScheme.onSurface,
            ),
          ),
        );
      });
    }

    return Material(
      color: colorScheme.surface.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        onPressed: () {},
        icon: Icon(Icons.favorite_border_rounded, color: colorScheme.onSurface),
      ),
    );
  }
}
