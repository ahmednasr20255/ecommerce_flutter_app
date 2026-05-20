import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../data/models/product_model.dart';

/// Controller for managing product images with GetX state management
class ImagesController extends GetxController {
  // Reactive state variables
  final RxString selectedImage = ''.obs;
  final RxList<String> productImages = <String>[].obs;

  /// Collect images from ProductModel
  void collectProductImages(ProductModel product) {
    final Set<String> uniqueImages = <String>{};

    // Add first image from images list as thumbnail
    if (product.images.isNotEmpty) {
      uniqueImages.add(product.images.first);
    }

    // Add all product images safely
    for (final image in product.images) {
      if (image.isNotEmpty) {
        uniqueImages.add(image);
      }
    }

    // Add variation images
    for (final variation in product.variations) {
      final variationImage = variation.image;

      if (variationImage != null && variationImage.isNotEmpty) {
        uniqueImages.add(variationImage);
      }
    }

    // Update reactive state
    productImages.assignAll(uniqueImages.toList());

    // Auto-select first image safely
    if (selectedImage.value.isEmpty && productImages.isNotEmpty) {
      selectedImage.value = productImages.first;
    }

    debugPrint(
        'ImagesController: Collected ${productImages.length} unique images');
  }

  /// Select a specific image
  void selectImage(String image) {
    if (productImages.contains(image)) {
      selectedImage.value = image;
      update();
      debugPrint('ImagesController: Selected image: $image');
    }
  }

  /// Currently selected product image (detail hero, viewer, thumbnails).
  String get selectedProductImage => selectedImage.value;

  /// Reset controller state
  void reset() {
    selectedImage.value = '';
    productImages.clear();
    debugPrint('ImagesController: Reset state');
  }

  /// Get current selected image
  String get currentImage => selectedImage.value;

  /// Get all available images
  List<String> get images => productImages.toList();
}
