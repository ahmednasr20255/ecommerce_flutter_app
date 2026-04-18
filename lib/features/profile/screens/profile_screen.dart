import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/containers/t_primary_header_container.dart';
import '../../../data/controllers/auth_controller.dart';
import '../../addresses/screens/user_addresses_screen.dart';
import '../../orders/bindings/orders_binding.dart';
import '../../orders/screens/orders_screen.dart';
import '../controllers/profile_controller.dart';
import '../widgets/t_settings_menu_tile.dart';
import '../widgets/t_user_profile_tile.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TPrimaryHeaderContainer(
              child: TUserProfileTile(
                userName: controller.userName,
                userEmail: controller.userEmail,
                imageAsset: ProfileController.profileImageAsset,
                onEditPressed: () {},
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionLabel(text: 'Account Settings'),
                  const SizedBox(height: 12),
                  TSettingsMenuTile(
                    title: 'My Orders',
                    icon: Icons.receipt_long_rounded,
                    onTap: () => Get.to(
                          () => const OrdersScreen(),
                          binding: OrdersBinding(),
                        ),
                  ),
                  const SizedBox(height: 10),
                  TSettingsMenuTile(
                    title: 'My Addresses',
                    icon: Icons.location_on_outlined,
                    onTap: () => Get.to(() => const UserAddressesScreen()),
                  ),
                  const SizedBox(height: 10),
                  TSettingsMenuTile(
                    title: 'Payment Methods',
                    icon: Icons.credit_card_rounded,
                    onTap: () {},
                  ),
                  const SizedBox(height: 28),
                  const _SectionLabel(text: 'App Settings'),
                  const SizedBox(height: 12),
                  Obx(
                    () => TSettingsMenuTile(
                      title: 'Notifications',
                      icon: Icons.notifications_outlined,
                      trailing: Switch.adaptive(
                        value: controller.notificationsEnabled.value,
                        onChanged: controller.setNotifications,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(
                    () => TSettingsMenuTile(
                      title: 'Dark Mode',
                      icon: Icons.dark_mode_outlined,
                      trailing: Switch.adaptive(
                        value: controller.darkModeEnabled.value,
                        onChanged: controller.setDarkMode,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.tonal(
                  onPressed: () {
                    // Get AuthController instance and call logout
                    final authController = Get.find<AuthController>();
                    authController.logout();
                  },
                  style: FilledButton.styleFrom(
                    foregroundColor: colorScheme.error,
                    backgroundColor: colorScheme.errorContainer.withValues(alpha: 0.35),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Log out',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.error,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
    );
  }
}
