import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../features/cart/controllers/cart_controller.dart';
import '../../../features/cart/screens/cart_screen.dart';
import '../products/cart_counter_icon.dart';
import 'appbar.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return TFAppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Home',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          Text(
            'Welcome back',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        Obx(() {
          if (!Get.isRegistered<CartController>()) {
            return const TCartCounterIcon(count: 0);
          }
          final cart = Get.find<CartController>();
          final _ = cart.items.length;
          return TCartCounterIcon(
            count: cart.totalQuantity,
            onPressed: () => Get.to(() => const CartScreen()),
          );
        }),
      ],
    );
  }
}

