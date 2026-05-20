import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../shop/controllers/images_controller.dart';
import '../screens/product_full_screen_image_viewer.dart';
import 't_product_image_content.dart';

/// Main hero image on product details; opens full-screen viewer on tap.
class TProductDetailMainImage extends StatelessWidget {
  const TProductDetailMainImage({
    super.key,
    this.height = double.infinity,
    this.fit = BoxFit.cover,
    this.borderRadius = 0,
  });

  final double height;
  final BoxFit fit;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: ProductFullScreenImageViewer.open,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Obx(() {
            final imagePath =
                Get.find<ImagesController>().selectedProductImage;
            return TProductImageContent(
              imagePath: imagePath,
              fit: fit,
            );
          }),
        ),
      ),
    );
  }
}
