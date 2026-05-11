import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../cart/bindings/cart_binding.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../cart/models/cart_line_item.dart';
import '../../shop/controllers/wishlist_controller.dart';
import '../data/product_reviews_content.dart';
import '../widgets/t_expandable_product_description.dart';
import '../widgets/t_product_detail_bottom_bar.dart';
import '../widgets/t_product_image_slider.dart';
import '../widgets/t_product_meta_data.dart';
import '../widgets/t_product_reviews_section.dart';
import '../widgets/t_rating_and_share.dart';
import 'product_reviews_screen.dart';
import '../widgets/t_variation_choice_chips_section.dart';
import '../../../common/widgets/products/main_product_image.dart';
import '../../shop/controllers/images_controller.dart';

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
    this.description,
    this.colorOptions,
    this.sizeOptions,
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
  final String? description;
  final List<String>? colorOptions;
  final List<String>? sizeOptions;

  static const List<String> _defaultColors = [
    'Black',
    'Navy',
    'Graphite',
    'White'
  ];
  static const List<String> _defaultSizes = ['S', 'M', 'L', 'XL'];

  static const String _defaultDescription =
      'Designed for everyday comfort and lasting quality. This piece features a tailored fit, '
      'breathable fabric, and refined finishing that works from casual outings to smart-casual '
      'occasions. Pair it with your favorite sneakers or dress it up with loafers. '
      'Machine wash cold with like colors; tumble dry low. Imported. '
      'Our commitment: if you are not satisfied, contact support within 30 days for a hassle-free return.';

  /// Builds detail view from a catalog `product` map (`title`, `brand`, `price`, `images`, `discount`, etc.).
  factory ProductDetailScreen.fromProduct(Map<String, dynamic> product) {
    // Get images array from product data
    final List<String> productImages = [];
    if (product['images'] is List) {
      productImages.addAll((product['images'] as List).map((e) => e.toString()).toList());
    } else if (product['image']?.toString().isNotEmpty == true) {
      productImages.add(product['image'].toString());
    }
    
    // Fallback to default image if no images found
    if (productImages.isEmpty) {
      productImages.add('assets/images/products/clothes/clothes_1.png');
    }

    // Safe price extraction logic
    double extractedPrice = 0;
    if (product['price'] != null) {
      extractedPrice = (product['price'] as num).toDouble();
    } else if (product['variations'] is List &&
        (product['variations'] as List).isNotEmpty) {
      final firstVariation = (product['variations'] as List).first;

      if (firstVariation is Map &&
          firstVariation['price'] != null) {
        extractedPrice = (firstVariation['price'] as num).toDouble();
      }
    }

    final discount = product['discount']?.toString() ?? '';

    final colors = (product['colors'] as List<dynamic>?)
        ?.map((e) => e.toString())
        .toList();

    final sizes =
        (product['sizes'] as List<dynamic>?)?.map((e) => e.toString()).toList();

    return ProductDetailScreen(
      title: product['title']?.toString() ?? '',
      brand: product['brand']?.toString() ?? '',
      price: extractedPrice,
      originalPrice: _originalPriceFromDiscount(
        extractedPrice,
        discount,
      ),
      images: productImages,
      discountLabel: discount.isEmpty ? null : discount,
      productData: product,
      description: product['description']?.toString(),
      colorOptions: colors,
      sizeOptions: sizes,
    );
  }

  static double _originalPriceFromDiscount(
      double salePrice, String discountText) {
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
  late int _selectedImageIndex;
  late int _selectedColorIndex;
  late int _selectedSizeIndex;
  late final ImagesController imagesController;

  List<String> get _images => widget.images.isNotEmpty
      ? widget.images
      : ['assets/images/products/clothes/clothes_1.png'];

  List<String> get _colors =>
      widget.colorOptions != null && widget.colorOptions!.isNotEmpty
          ? widget.colorOptions!
          : ProductDetailScreen._defaultColors;

  List<String> get _sizes =>
      widget.sizeOptions != null && widget.sizeOptions!.isNotEmpty
          ? widget.sizeOptions!
          : ProductDetailScreen._defaultSizes;

  String get _description =>
      widget.description != null && widget.description!.trim().isNotEmpty
          ? widget.description!.trim()
          : ProductDetailScreen._defaultDescription;

  @override
  void initState() {
    super.initState();

    _selectedImageIndex = 0;
    _selectedColorIndex = 0;
    _selectedSizeIndex = 0;

    if (!Get.isRegistered<ImagesController>()) {
      Get.put(ImagesController(), permanent: true);
    }

    imagesController = Get.find<ImagesController>();

    // IMPORTANT FIX
    final images = widget.images;

    debugPrint('=== PRODUCT IMAGES ===');
    debugPrint(images.toString());

    if (images.isNotEmpty) {
      imagesController.productImages.assignAll(images);
      imagesController.selectedImage.value = images.first;
    }
  }

  void _syncSelectionBounds() {
    if (_selectedColorIndex >= _colors.length) {
      _selectedColorIndex = 0;
    }
    if (_selectedSizeIndex >= _sizes.length) {
      _selectedSizeIndex = 0;
    }
    if (_selectedImageIndex >= _images.length) {
      _selectedImageIndex = 0;
    }
  }

  void _addToCartAndNavigate() {
    if (!Get.isRegistered<CartController>()) {
      CartBinding().dependencies();
    }
    final cart = Get.find<CartController>();
    final size = _sizes[_selectedSizeIndex.clamp(0, _sizes.length - 1)];
    final color = _colors[_selectedColorIndex.clamp(0, _colors.length - 1)];
    final image = _images[_selectedImageIndex.clamp(0, _images.length - 1)];
    final id = '${widget.title}|$size|$color|$image';
    cart.addOrIncrementLine(
      CartLineItem(
        id: id,
        image: image,
        brand: widget.brand,
        title: widget.title,
        size: size,
        color: color,
        unitPrice: widget.price,
        quantity: 1,
      ),
    );
    Get.toNamed('/cart');
  }

  @override
  Widget build(BuildContext context) {
    _syncSelectionBounds();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final scrollBottomPad = MediaQuery.paddingOf(context).bottom + 72;
    const heroHeight = 360.0;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      bottomNavigationBar: TProductDetailBottomBar(
        unitPrice: widget.price,
        onAddToCart: _addToCartAndNavigate,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: scrollBottomPad),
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
                      child: MainProductImage(
                        height: double.infinity,
                        fit: BoxFit.cover,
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
                    child:
                        _FavoriteOverlayButton(productData: widget.productData),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: _images.length > 1
                  ? const TProductImageSlider()
                  : const SizedBox.shrink(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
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
                  const SizedBox(height: 28),
                  TVariationChoiceChipsSection(
                    label: 'Color',
                    options: _colors,
                    selectedIndex:
                        _selectedColorIndex.clamp(0, _colors.length - 1),
                    onSelected: (i) => setState(() => _selectedColorIndex = i),
                  ),
                  const SizedBox(height: 22),
                  TVariationChoiceChipsSection(
                    label: 'Size',
                    options: _sizes,
                    selectedIndex:
                        _selectedSizeIndex.clamp(0, _sizes.length - 1),
                    onSelected: (i) => setState(() => _selectedSizeIndex = i),
                  ),
                  const SizedBox(height: 28),
                  TExpandableProductDescription(text: _description),
                  const SizedBox(height: 28),
                  TProductReviewsSection(
                    brand: widget.brand,
                    averageRating: widget.rating,
                    totalCount: widget.reviewCount ?? 128,
                    reviews: ProductReviewsContent.previewItemsFor(
                      title: widget.title,
                      brand: widget.brand,
                      imagePath: _images.first,
                    ),
                    headerTrailing: TextButton(
                      onPressed: () {
                        final total = widget.reviewCount ?? 128;
                        Get.to(
                          () => ProductReviewsScreen(
                            productTitle: widget.title,
                            averageRating: widget.rating,
                            totalReviewCount: total,
                            starCounts: ProductReviewsScreen.scaleCountsToTotal(
                              ProductReviewsScreen.sampleStarCounts(),
                              total,
                            ),
                            reviews: ProductReviewsContent.fullEntriesFor(
                              title: widget.title,
                              brand: widget.brand,
                              imagePath: _images.first,
                            ),
                          ),
                        );
                      },
                      child: Text(
                        'See all',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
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
