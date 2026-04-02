import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/navigation/controllers/navigation_controller.dart';
import '../formatters/formatters.dart';

class Helpers {
  // Navigation
  static Future<T?> to<T>(Widget page) => Get.to<T>(() => page) ?? Future<T?>.value(null);

  /// Opens wishlist: switches tab when [NavigationMenu] is active, otherwise pushes `/wishlist`.
  static void openWishlist() {
    if (Get.isRegistered<NavigationController>()) {
      Get.find<NavigationController>().goToWishlist();
    } else {
      Get.toNamed('/wishlist');
    }
  }
  static Future<T?> offAll<T>(Widget page) => Get.offAll<T>(() => page) ?? Future<T?>.value(null);
  static void back<T>([T? result]) => Get.back<T>(result: result);

  // Theme
  static bool isDarkMode(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  // Price calculation helpers
  static double discountedPrice({
    required num price,
    required num discountPercent,
  }) {
    final double p = price.toDouble();
    final double d = discountPercent.clamp(0, 100).toDouble();
    return double.parse((p * (1 - d / 100)).toStringAsFixed(2));
  }

  static String formattedPrice(
    num amount, {
    String locale = 'en_US',
    String symbol = '\$',
  }) {
    return AppFormatters.currency(amount, locale: locale, symbol: symbol);
  }
}

