import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class VariationController extends GetxController {
  final RxString selectedColor = ''.obs;
  final RxString selectedSize = ''.obs;
  final RxString selectedImage = ''.obs;
  final RxDouble selectedPrice = 0.0.obs;
  final RxInt selectedStock = 0.obs;

  final RxList<Map<String, dynamic>> variations = <Map<String, dynamic>>[].obs;

  final RxList<String> productImages = <String>[].obs;

  /// INIT PRODUCT
  void initializeProduct({
    required List<Map<String, dynamic>> variations,
    required List<String> productImages,
  }) {
    this.variations.assignAll(variations);
    this.productImages.assignAll(productImages);

    debugPrint('=== VARIATION INIT ===');
    debugPrint('Variations: ${variations.length}');
    debugPrint('Images: ${productImages.length}');

    if (variations.isNotEmpty) {
      selectVariation(variations.first);
    } else if (productImages.isNotEmpty) {
      selectedImage.value = productImages.first;
    }
  }

  /// SELECT BY FULL VARIATION
  void selectVariation(Map<String, dynamic> variation) {
    final color = (variation['color'] ?? '').toString().toLowerCase();
    final size = (variation['size'] ?? '').toString().toUpperCase();
    final image = (variation['image'] ?? '').toString();

    // SAFE PRICE
    double price = 0.0;
    final rawPrice = variation['price'];
    if (rawPrice is int) {
      price = rawPrice.toDouble();
    } else if (rawPrice is double) {
      price = rawPrice;
    } else if (rawPrice is String) {
      price = double.tryParse(rawPrice) ?? 0.0;
    }

    // SAFE STOCK
    int stock = 0;
    final rawStock = variation['stock'];
    if (rawStock is int) {
      stock = rawStock;
    } else if (rawStock is double) {
      stock = rawStock.toInt();
    } else if (rawStock is String) {
      stock = int.tryParse(rawStock) ?? 0;
    }

    selectedColor.value = color;
    selectedSize.value = size;
    selectedImage.value = image;
    selectedPrice.value = price;
    selectedStock.value = stock;

    debugPrint('=== SELECTED VARIATION ===');
    debugPrint('Color: $color');
    debugPrint('Size: $size');
    debugPrint('Price: $price');
    debugPrint('Stock: $stock');
  }

  /// SELECT COLOR ONLY (FIXED)
  void selectColor(String color) {
    final normalizedColor = color.toLowerCase();
    selectedColor.value = normalizedColor;

    _matchByColor();
  }

  /// SELECT SIZE ONLY
  void selectSize(String size) {
    selectedSize.value = size.toUpperCase();
    _matchByColorAndSize();
  }

  /// MATCH BY COLOR ONLY (IMPORTANT FIX)
  void _matchByColor() {
    final matched = variations.firstWhereOrNull(
      (v) => (v['color'] ?? '').toString().toLowerCase() == selectedColor.value,
    );

    if (matched != null) {
      selectVariation(matched);
    } else {
      debugPrint(' No variation found for color only');
    }
  }

  /// MATCH BY COLOR + SIZE
  void _matchByColorAndSize() {
    final matched = variations.firstWhereOrNull(
      (v) =>
          (v['color'] ?? '').toString().toLowerCase() == selectedColor.value &&
          (v['size'] ?? '').toString().toUpperCase() == selectedSize.value,
    );

    if (matched != null) {
      selectVariation(matched);
    } else {
      debugPrint(' No variation found for color + size');
    }
  }

  /// RESET (IMPORTANT)
  void reset() {
    selectedColor.value = '';
    selectedSize.value = '';
    selectedImage.value = '';
    selectedPrice.value = 0.0;
    selectedStock.value = 0;
    variations.clear();
    productImages.clear();
  }

  /// AVAILABLE COLORS
  List<String> getAvailableColors() {
    final Set<String> colors = {};

    for (final v in variations) {
      final c = v['color']?.toString();
      if (c != null) colors.add(c.toLowerCase());
    }

    return colors.toList();
  }

  /// AVAILABLE SIZES
  List<String> getAvailableSizes() {
    final Set<String> sizes = {};

    for (final v in variations) {
      final s = v['size']?.toString();
      if (s != null) sizes.add(s.toUpperCase());
    }

    return sizes.toList();
  }

  bool get isInStock => selectedStock.value > 0;

  /// GETTERS
  String get currentColor => selectedColor.value;
  String get currentSize => selectedSize.value;
  String get currentImage => selectedImage.value;
  double get currentPrice => selectedPrice.value;
  int get currentStock => selectedStock.value;
}
