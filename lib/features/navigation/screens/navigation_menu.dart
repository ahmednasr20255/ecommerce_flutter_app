import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/navigation_controller.dart';
import '../../../common/widgets/appbar/appbar.dart';
import '../../../common/widgets/icons/cart_counter_icon.dart';
import 'home_screen.dart';
import 'store_screen.dart';
import 'wishlist_screen.dart';
import 'profile_screen.dart';

class NavigationMenu extends GetView<NavigationController> {
  const NavigationMenu({super.key});

  static final List<Widget> _tabs = <Widget>[
    const HomeScreen(),
    const StoreScreen(),
    const WishlistScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: TFAppBar(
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
      ),
      body: Obx(
        () => IndexedStack(
          index: controller.selectedIndex.value,
          children: _tabs,
        ),
      ),
      bottomNavigationBar: Obx(
        () => NavigationBar(
          indicatorColor: colorScheme.primaryContainer,
          selectedIndex: controller.selectedIndex.value,
          onDestinationSelected: controller.changeIndex,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront_rounded),
              label: 'Store',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Wishlist',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

