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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        actions: [
          Obx(
            () => IconButton(
              onPressed:
                  controller.isLoading ? null : controller.refreshUserData,
              icon: controller.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.user == null) {
          return const Center(
            child: Text('Profile not found'),
          );
        }

        return SingleChildScrollView(
          child: Column(
            children: [
              TPrimaryHeaderContainer(
                child: Obx(() => TUserProfileTile(
                      userName: controller.user!.displayName,
                      userEmail: controller.user!.email,
                      imageAsset: 'assets/images/placeholder.png',
                      imageUrl: controller.user!.photoURL,
                      onEditPressed: () => _showEditProfileDialog(),
                      onImageTap: () => controller.pickAndUploadProfileImage(),
                      isUploadingImage: controller.isUploadingImage,
                    )),
              ),
              const SizedBox(height: 20),
              TSettingsMenuTile(
                title: 'My Orders',
                icon: Icons.receipt_long_rounded,
                onTap: () => Get.to(
                  () => const OrdersScreen(),
                  binding: OrdersBinding(),
                ),
              ),
              TSettingsMenuTile(
                title: 'My Addresses',
                icon: Icons.location_on_outlined,
                onTap: () => Get.to(() => const UserAddressesScreen()),
              ),
              TSettingsMenuTile(
                title: 'Edit Profile',
                icon: Icons.edit,
                onTap: _showEditProfileDialog,
              ),
              TSettingsMenuTile(
                title: 'Delete Account',
                icon: Icons.delete_forever,
                onTap: _showDeleteAccountDialog,
              ),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final authController = Get.find<AuthController>();
                      authController.logout();
                    },
                    child: const Text('Logout'),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  void _showEditProfileDialog() {
    final nameController =
        TextEditingController(text: controller.user!.displayName);
    final phoneController =
        TextEditingController(text: controller.user!.phoneNumber ?? '');

    Get.dialog(
      AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              controller.nameController.text = nameController.text;
              controller.phoneController.text = phoneController.text;
              controller.updateUserData();
              Get.back();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Account'),
        content: const Text('Are you sure? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteUserAccount();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
