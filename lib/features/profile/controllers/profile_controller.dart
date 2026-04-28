import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/models/user_model.dart';
import '../../../data/repositories/user_repository.dart';

/// Profile controller for managing user profile with GetX
class ProfileController extends GetxController {
  late final UserRepository _userRepository;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Reactive state variables
  final Rx<UserModel?> _user = Rx<UserModel?>(null);
  final RxBool _isLoading = false.obs;
  final RxBool _isUpdating = false.obs;
  final RxBool _isDeleting = false.obs;
  final RxBool _isUploadingImage = false.obs;
  final RxString _errorMessage = ''.obs;
  final RxString _successMessage = ''.obs;

  // Form controllers for editing
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;

  // Getters for reactive state
  UserModel? get user => _user.value;
  bool get isLoading => _isLoading.value;
  bool get isUpdating => _isUpdating.value;
  bool get isDeleting => _isDeleting.value;
  bool get isUploadingImage => _isUploadingImage.value;
  String get errorMessage => _errorMessage.value;
  String get successMessage => _successMessage.value;

  // Getters for form controllers
  TextEditingController get nameController => _nameController;
  TextEditingController get phoneController => _phoneController;
  TextEditingController get emailController => _emailController;

  // Computed properties
  bool get isUserLoaded => _user.value != null;
  bool get hasChanges {
    if (_user.value == null) return false;
    return _nameController.text.trim() != _user.value!.displayName.trim() ||
        _phoneController.text.trim() !=
            (_user.value!.phoneNumber ?? '').trim() ||
        _emailController.text.trim() != _user.value!.email.trim();
  }

  @override
  void onInit() {
    super.onInit();
    _userRepository = Get.find<UserRepository>();
    _initializeControllers();
    _fetchUserData();
  }

  @override
  void onClose() {
    _disposeControllers();
    super.onClose();
  }

  /// Initialize text controllers
  void _initializeControllers() {
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
  }

  /// Dispose text controllers
  void _disposeControllers() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
  }

  /// Fetch user data from Firestore with caching
  Future<void> _fetchUserData() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        _errorMessage.value = 'User not authenticated';
        return;
      }

      debugPrint(' Fetching user data for: $userId');

      // Check if we already have cached data
      if (_user.value != null && _user.value!.id == userId) {
        debugPrint(' Using cached user data');
        return;
      }

      final userData = await _userRepository.getUserById(userId);
      if (userData != null) {
        _user.value = userData;
        _updateControllersWithUserData();
        debugPrint(' User data fetched successfully');
        debugPrint(' User: ${userData.displayName} (${userData.email})');
      } else {
        _errorMessage.value = 'User profile not found';
        debugPrint('❌ User profile not found');
      }
    } catch (e) {
      _errorMessage.value = 'Failed to load user data';
      debugPrint('❌ Error fetching user data: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  /// Update controllers with current user data
  void _updateControllersWithUserData() {
    if (_user.value == null) return;

    _nameController.text = _user.value!.displayName;
    _phoneController.text = _user.value!.phoneNumber ?? '';
    _emailController.text = _user.value!.email;
  }

  /// Refresh user data (force fetch from Firestore)
  Future<void> refreshUserData() async {
    _user.value = null; // Clear cache
    await _fetchUserData();
  }

  /// Update user profile
  Future<void> updateUserData() async {
    if (_user.value == null) {
      _errorMessage.value = 'No user data to update';
      return;
    }

    if (!hasChanges) {
      _successMessage.value = 'No changes to save';
      _showSuccessMessage();
      return;
    }

    try {
      _isUpdating.value = true;
      _errorMessage.value = '';

      final updatedUser = _user.value!.copyWith(
        displayName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        lastLoginAt: DateTime.now(),
      );

      debugPrint(' Updating user profile...');
      debugPrint(' New name: ${updatedUser.displayName}');
      debugPrint(' New phone: ${updatedUser.phoneNumber}');

      await _userRepository.updateUserProfile(updatedUser);

      // Update local state
      _user.value = updatedUser;
      _successMessage.value = 'Profile updated successfully';

      _showSuccessMessage();
      debugPrint(' User profile updated successfully');
    } catch (e) {
      _errorMessage.value = 'Failed to update profile';
      debugPrint(' Error updating user profile: $e');
      _showErrorMessage();
    } finally {
      _isUpdating.value = false;
    }
  }

  /// Delete user account with re-authentication
  Future<void> deleteUserAccount() async {
    if (_user.value == null) {
      _errorMessage.value = 'No user data to delete';
      return;
    }

    try {
      _isDeleting.value = true;
      _errorMessage.value = '';

      debugPrint('🗑️ Starting account deletion process...');

      // Show re-authentication dialog
      final reauthenticated = await _showReauthenticationDialog();
      if (!reauthenticated) {
        _isDeleting.value = false;
        return;
      }

      // Delete user account
      await _userRepository.deleteUserAccount();

      _successMessage.value = 'Account deleted successfully';
      _showSuccessMessage();

      // Navigate to login after a short delay
      await Future.delayed(const Duration(seconds: 2));
      Get.offAllNamed('/login');

      debugPrint('✅ Account deleted successfully');
    } catch (e) {
      _errorMessage.value = 'Failed to delete account';
      debugPrint('❌ Error deleting account: $e');
      _showErrorMessage();
    } finally {
      _isDeleting.value = false;
    }
  }

  /// Add product to wishlist
  Future<void> addToWishlist(String productId) async {
    try {
      await _userRepository.addToWishlist(productId);

      // Update local user data
      if (_user.value != null) {
        final updatedWishlist = Set<String>.from(_user.value!.wishlist)
          ..add(productId);
        _user.value = _user.value!.copyWith(wishlist: updatedWishlist.toList());
      }

      Get.snackbar(
        'Added to Wishlist',
        'Product has been added to your wishlist',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      _errorMessage.value = 'Failed to add to wishlist';
      _showErrorMessage();
      debugPrint('❌ Error adding to wishlist: $e');
    }
  }

  /// Remove product from wishlist
  Future<void> removeFromWishlist(String productId) async {
    try {
      await _userRepository.removeFromWishlist(productId);

      // Update local user data
      if (_user.value != null) {
        final updatedWishlist = Set<String>.from(_user.value!.wishlist)
          ..remove(productId);
        _user.value = _user.value!.copyWith(wishlist: updatedWishlist.toList());
      }

      Get.snackbar(
        'Removed from Wishlist',
        'Product has been removed from your wishlist',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      _errorMessage.value = 'Failed to remove from wishlist';
      _showErrorMessage();
      debugPrint('❌ Error removing from wishlist: $e');
    }
  }

  /// Toggle wishlist item
  Future<bool> toggleWishlist(String productId) async {
    if (_user.value == null) return false;

    final isInWishlist = _user.value!.wishlist.contains(productId);

    if (isInWishlist) {
      await removeFromWishlist(productId);
    } else {
      await addToWishlist(productId);
    }

    return !isInWishlist;
  }

  /// Check if product is in wishlist
  bool isProductInWishlist(String productId) {
    return _user.value?.wishlist.contains(productId) ?? false;
  }

  /// Update user preferences
  Future<void> updatePreferences(Map<String, dynamic> preferences) async {
    try {
      await _userRepository.updatePreferences(preferences);

      // Update local user data
      if (_user.value != null) {
        _user.value = _user.value!.copyWith(preferences: preferences);
      }

      debugPrint('✅ User preferences updated');
    } catch (e) {
      _errorMessage.value = 'Failed to update preferences';
      _showErrorMessage();
      debugPrint('❌ Error updating preferences: $e');
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage.value = '';
  }

  /// Clear success message
  void clearSuccessMessage() {
    _successMessage.value = '';
  }

  /// Show error message as snackbar
  void _showErrorMessage() {
    Get.snackbar(
      'Error',
      _errorMessage.value,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  /// Show success message as snackbar
  void _showSuccessMessage() {
    Get.snackbar(
      'Success',
      _successMessage.value,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  /// Reset form to original user data
  void resetForm() {
    if (_user.value != null) {
      _updateControllersWithUserData();
    }
    clearError();
    clearSuccessMessage();
  }

  /// Pick and upload profile image
  Future<void> pickAndUploadProfileImage() async {
    if (_user.value == null) {
      _errorMessage.value = 'User not loaded';
      _showErrorMessage();
      return;
    }

    try {
      _isUploadingImage.value = true;
      _errorMessage.value = '';

      debugPrint('📷 Picking profile image...');

      // Pick image from gallery
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image == null) {
        debugPrint('❌ No image selected');
        return;
      }

      debugPrint('📤 Uploading image to Cloudinary...');

      // Upload image to Cloudinary
      final imageUrl = await _userRepository.uploadProfileImage(
        _user.value!.id,
        image,
      );

      debugPrint('💾 Saving image URL to Firestore...');

      // Update user image URL in Firestore
      await _userRepository.updateUserImage(_user.value!.id, imageUrl);

      // Update local user photoURL
      _user.value = _user.value!.copyWith(photoURL: imageUrl);

      _successMessage.value = 'Profile image updated successfully';
      _showSuccessMessage();

      debugPrint('✅ Profile image updated successfully');
    } catch (e) {
      _errorMessage.value = 'Failed to update profile image';
      _showErrorMessage();
      debugPrint('❌ Error updating profile image: $e');
    } finally {
      _isUploadingImage.value = false;
    }
  }

  /// Show re-authentication dialog
  Future<bool> _showReauthenticationDialog() async {
    final passwordController = TextEditingController();

    final result = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Re-authentication Required'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please enter your password to re-authenticate'),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  final credential = EmailAuthProvider.credential(
                    email: _user.value!.email,
                    password: passwordController.text,
                  );

                  await _auth.currentUser
                      ?.reauthenticateWithCredential(credential);
                  Get.back(result: true);
                } catch (e) {
                  Get.snackbar(
                    'Error',
                    'Invalid credentials',
                    backgroundColor: Colors.red,
                    colorText: Colors.white,
                  );
                }
              },
              child: const Text('Authenticate'),
            ),
          ],
        ),
      ),
    );

    return result ?? false;
  }

  static const String profileImageAsset =
      'assets/images/profile/user_profile.png';

  final RxBool notificationsEnabled = true.obs;
  final RxBool darkModeEnabled = false.obs;

  void setNotifications(bool value) => notificationsEnabled.value = value;

  void setDarkMode(bool value) => darkModeEnabled.value = value;
}
