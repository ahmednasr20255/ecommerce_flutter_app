import 'package:flutter/material.dart';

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
      actions: const [
        TCartCounterIcon(count: 3),
      ],
    );
  }
}

