import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TFAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TFAppBar({
    super.key,
    this.title,
    this.showBackArrow = false,
    this.leadingIcon,
    this.actions,
  });

  final Widget? title;
  final bool showBackArrow;
  final IconData? leadingIcon;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppBar(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      leading: showBackArrow
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: Get.back,
            )
          : (leadingIcon != null
              ? IconButton(
                  icon: Icon(leadingIcon),
                  onPressed: () {},
                )
              : null),
      title: title,
      centerTitle: false,
      actions: actions,
      elevation: 0,
    );
  }
}

/// Design-doc name for [TFAppBar] — same widget, same behavior.
typedef TAppBar = TFAppBar;

