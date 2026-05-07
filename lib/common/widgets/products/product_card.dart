import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../features/shop/controllers/wishlist_controller.dart';
import '../../../utils/helpers/helpers.dart';

class TProductCardVertical extends StatelessWidget {
  const TProductCardVertical({
    super.key,
    required this.title,
    required this.brand,
    required this.price,
    required this.image,
    this.discountText = '-25%',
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
  final String discountText;
  final bool isFavorite;
  /// When set and [WishlistController] is registered, heart state syncs with wishlist.
  final Map<String, dynamic>? productData;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;
  final VoidCallback? onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      elevation: 1.5,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: colorScheme.surfaceContainerHighest,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: image.startsWith('http') 
                        ? Image.network(
                            image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.image_not_supported_outlined,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          )
                        : Image.asset(
                            image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.image_not_supported_outlined,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                  ),
                ),
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      discountText,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Material(
                    color: colorScheme.surface.withValues(alpha: 0.9),
                    shape: const CircleBorder(),
                    child: _buildFavoriteIconButton(colorScheme),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        brand,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    Icon(
                      Icons.verified_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '\$${price.toStringAsFixed(0)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.add, color: colorScheme.onPrimary),
                        onPressed: onAddToCart,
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
    );
  }

  Widget _buildFavoriteIconButton(ColorScheme colorScheme) {
    if (productData != null && Get.isRegistered<WishlistController>()) {
      final data = productData!;
      return Obx(() {
        final wc = Get.find<WishlistController>();
        final fav = wc.isFavorite(data);
        return IconButton(
          onPressed: onFavoriteTap ?? () => wc.toggleFavorite(data),
          icon: Icon(
            fav ? Icons.favorite : Icons.favorite_border,
            color: fav ? colorScheme.error : colorScheme.onSurfaceVariant,
            size: 18,
          ),
        );
      });
    }
    return IconButton(
      onPressed: onFavoriteTap ?? () => Helpers.openWishlist(),
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? colorScheme.error : colorScheme.onSurfaceVariant,
        size: 18,
      ),
    );
  }
}

/// Alias matching common naming; same as [TProductCardVertical].
typedef ProductVerticalCard = TProductCardVertical;

