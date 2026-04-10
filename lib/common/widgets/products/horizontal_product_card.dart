import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../features/shop/controllers/wishlist_controller.dart';
import '../../../utils/helpers/helpers.dart';

/// Horizontally laid out product row: image (badge + favorite) + title, brand, price, add action.
///
/// Reusable on category, promo rails, subcategory screens, etc.
class HorizontalProductCard extends StatelessWidget {
  const HorizontalProductCard({
    super.key,
    required this.title,
    required this.brand,
    required this.price,
    required this.image,
    this.saleBadgeText = 'SALE',
    this.showSaleBadge = true,
    this.isFavorite = false,
    this.productData,
    this.onTap,
    this.onAddToCart,
    this.onFavoriteTap,
  });

  final String title;
  final String brand;
  final double price;
  final String image;
  final String saleBadgeText;
  final bool showSaleBadge;

  /// When [productData] is set and [WishlistController] exists, heart syncs with wishlist.
  final bool isFavorite;
  final Map<String, dynamic>? productData;

  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;
  final VoidCallback? onFavoriteTap;

  static const double _imageExtent = 112;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.38),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: _imageExtent,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: ColoredBox(
                            color: colorScheme.surfaceContainerHigh.withValues(alpha: 0.55),
                            child: Image.asset(
                              image,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.image_not_supported_outlined,
                                color: colorScheme.onSurfaceVariant,
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (showSaleBadge && saleBadgeText.isNotEmpty)
                        Positioned(
                          top: 6,
                          left: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: colorScheme.error,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              saleBadgeText,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onError,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Material(
                          color: colorScheme.surface.withValues(alpha: 0.92),
                          shape: const CircleBorder(),
                          clipBehavior: Clip.antiAlias,
                          child: _favoriteIconButton(colorScheme),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        brand,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              r'$' + price.toStringAsFixed(2),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colorScheme.primary,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.tonal(
                            onPressed: onAddToCart,
                            style: FilledButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Add',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _favoriteIconButton(ColorScheme colorScheme) {
    if (productData != null && Get.isRegistered<WishlistController>()) {
      final data = productData!;
      return Obx(() {
        final wc = Get.find<WishlistController>();
        final fav = wc.isFavorite(data);
        return IconButton(
          padding: const EdgeInsets.all(6),
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          onPressed: onFavoriteTap ?? () => wc.toggleFavorite(data),
          icon: Icon(
            fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 18,
            color: fav ? colorScheme.error : colorScheme.onSurfaceVariant,
          ),
        );
      });
    }
    return IconButton(
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      onPressed: onFavoriteTap ?? () => Helpers.openWishlist(),
      icon: Icon(
        isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        size: 18,
        color: isFavorite ? colorScheme.error : colorScheme.onSurfaceVariant,
      ),
    );
  }
}
