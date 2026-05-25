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

  /// MATCH BY COLOR (keeps current size when possible)
  void _matchByColor() {
    if (selectedSize.value.isNotEmpty) {
      final sized = variations.firstWhereOrNull(
        (v) =>
            (v['color'] ?? '').toString().toLowerCase() ==
                selectedColor.value &&
            (v['size'] ?? '').toString().toUpperCase() == selectedSize.value,
      );
      if (sized != null) {
        selectVariation(sized);
        return;
      }
    }

    final matched = variations.firstWhereOrNull(
      (v) =>
          (v['color'] ?? '').toString().toLowerCase() == selectedColor.value,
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

  /// AVAILABLE SIZES (for the currently selected color, when set)
  List<String> getAvailableSizes() {
    final Set<String> sizes = {};
    final colorFilter = selectedColor.value;

    for (final v in variations) {
      if (colorFilter.isNotEmpty) {
        final c = (v['color'] ?? '').toString().toLowerCase();
        if (c != colorFilter) continue;
      }
      final s = v['size']?.toString();
      if (s != null && s.isNotEmpty) sizes.add(s.toUpperCase());
    }

    final list = sizes.toList();
    const order = ['XS', 'S', 'M', 'L', 'XL', 'XXL', 'ONE SIZE'];
    list.sort((a, b) {
      final ia = order.indexOf(a);
      final ib = order.indexOf(b);
      if (ia == -1 && ib == -1) return a.compareTo(b);
      if (ia == -1) return 1;
      if (ib == -1) return -1;
      return ia.compareTo(ib);
    });
    return list;
  }

  /// AVAILABLE COLORS (for the currently selected size, when set)
  List<String> getAvailableColors() {
    final Set<String> colors = {};
    final sizeFilter = selectedSize.value;

    for (final v in variations) {
      if (sizeFilter.isNotEmpty) {
        final s = (v['size'] ?? '').toString().toUpperCase();
        if (s != sizeFilter) continue;
      }
      final c = v['color']?.toString();
      if (c != null && c.isNotEmpty) colors.add(c.toLowerCase());
    }

    return colors.toList();
  }

  bool get isInStock => selectedStock.value > 0;

  /// GETTERS
  String get currentColor => selectedColor.value;
  String get currentSize => selectedSize.value;
  String get currentImage => selectedImage.value;
  double get currentPrice => selectedPrice.value;
  int get currentStock => selectedStock.value;
}
