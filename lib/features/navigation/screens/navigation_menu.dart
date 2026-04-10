import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/navigation_controller.dart';
import '../../../common/widgets/appbar/home_appbar.dart';
import 'product_screen.dart';
import '../../shop/screens/store_screen.dart';
import '../../shop/screens/wishlist_screen.dart';
import '../../profile/screens/profile_screen.dart';

class NavigationMenu extends GetView<NavigationController> {
  const NavigationMenu({super.key});

  /// Always returns a valid index for [IndexedStack] (never out of range).
  static int _safeTabIndex(int raw, int tabWidgetCount) {
    if (tabWidgetCount <= 0) return 0;
    if (raw < 0) return 0;
    if (raw >= tabWidgetCount) return tabWidgetCount - 1;
    return raw;
  }

  static final List<Widget> _tabs = <Widget>[
    const ProductScreen(),
    const StoreScreen(),
    const WishlistScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const labels = ['Home', 'Store', 'Wishlist', 'Profile'];
    const icons = [
      Icons.home_rounded,
      Icons.storefront_rounded,
      Icons.favorite_rounded,
      Icons.person_rounded,
    ];

    return Scaffold(
      appBar: const HomeAppBar(),
      body: Obx(() {
        final raw = controller.selectedIndex.value;
        final int safeIndex = _safeTabIndex(raw, _tabs.length);
        if (raw != safeIndex) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (controller.selectedIndex.value == raw) {
              controller.changeIndex(safeIndex);
            }
          });
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: List.generate(labels.length, (index) {
                  final isSelected = safeIndex == index;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index == labels.length - 1 ? 0 : 8,
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => controller.changeIndex(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? colorScheme.primaryContainer
                                : colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: colorScheme.outlineVariant),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                icons[index],
                                size: 18,
                                color: isSelected
                                    ? colorScheme.onPrimaryContainer
                                    : colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  labels[index],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? colorScheme.onPrimaryContainer
                                        : colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: safeIndex,
                children: _tabs,
              ),
            ),
          ],
        );
      }),
    );
  }
}
