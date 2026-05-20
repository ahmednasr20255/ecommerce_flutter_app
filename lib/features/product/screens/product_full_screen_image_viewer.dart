import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../shop/controllers/images_controller.dart';
import '../widgets/t_product_image_content.dart';

/// Full-screen preview for [ImagesController.selectedProductImage].
class ProductFullScreenImageViewer extends StatelessWidget {
  const ProductFullScreenImageViewer({super.key});

  static void open() {
    final image = Get.find<ImagesController>().selectedProductImage;
    if (image.isEmpty) return;

    Get.to(
      () => const ProductFullScreenImageViewer(),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.viewPaddingOf(context).top;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Obx(() {
            final imagePath =
                Get.find<ImagesController>().selectedProductImage;
            return TProductImageContent(
              imagePath: imagePath,
              fit: BoxFit.contain,
              placeholderIconSize: 64,
            );
          }),
          Positioned(
            top: topInset + 8,
            left: 8,
            child: Material(
              color: Colors.white.withValues(alpha: 0.14),
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: IconButton(
                onPressed: Get.back,
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
