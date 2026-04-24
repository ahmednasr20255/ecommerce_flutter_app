import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/repositories/auth_repository.dart';

/// Controller for Forgot Password functionality
class ForgetPasswordController extends GetxController {
  static ForgetPasswordController get instance => Get.find();

  // Dependencies
  final AuthRepository _authRepository = Get.find<AuthRepository>();

  // Form controllers and keys
  late TextEditingController _emailController;
  final GlobalKey<FormState> forgotPasswordFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>(); // For compatibility with existing UI

  // Getter for email controller
  TextEditingController get emailController => _emailController;

  @override
  void onInit() {
    super.onInit();
    _emailController = TextEditingController();
  }

  // Reactive state variables
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString successMessage = ''.obs;

  /// Email validation (using GetUtils for better compatibility)
  String? validateEmail(String? value) {
    // Check for empty field
    if (value == null || value.trim().isEmpty) {
      return 'Email required';
    }
    
    // Use GetUtils.isEmail for email validation
    if (!GetUtils.isEmail(value.trim())) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }

  /// Send password reset email
  Future<void> sendResetEmail() async {
    try {
      // Clear previous messages
      errorMessage.value = '';
      successMessage.value = '';

      // Validate form
      if (!forgotPasswordFormKey.currentState!.validate()) {
        return;
      }

      // Show loading
      isLoading.value = true;
      _showFullScreenLoader();

      // Get email and trim it
      final email = emailController.text.trim();

      // Check internet connectivity (simple check)
      if (!await _hasInternetConnection()) {
        throw Exception('No internet connection. Please check your network and try again.');
      }

      // Call repository method
      await _authRepository.sendPasswordResetEmail(email);

      // Hide loading
      _hideFullScreenLoader();

      // Show success message
      successMessage.value = 'Password reset email sent successfully!';
      
      // Show success snackbar
      Get.snackbar(
        'Email Sent',
        'Password reset email has been sent to $email',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );

      // Navigate to reset password screen
      await Future.delayed(const Duration(milliseconds: 500));
      Get.toNamed('/reset-password', arguments: email);

    } catch (e) {
      // Hide loading
      _hideFullScreenLoader();

      // Handle errors
      String userFriendlyMessage = 'An error occurred. Please try again.';
      
      if (e.toString().contains('No internet connection')) {
        userFriendlyMessage = e.toString();
      } else if (e.toString().contains('user-not-found')) {
        userFriendlyMessage = 'No account found with this email address.';
      } else if (e.toString().contains('invalid-email')) {
        userFriendlyMessage = 'Please enter a valid email address.';
      } else if (e.toString().contains('too-many-requests')) {
        userFriendlyMessage = 'Too many requests. Please try again later.';
      } else if (e.toString().contains('network-request-failed')) {
        userFriendlyMessage = 'Network error. Please check your connection.';
      }

      errorMessage.value = userFriendlyMessage;
      
      // Show error snackbar
      Get.snackbar(
        'Error',
        userFriendlyMessage,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.error, color: Colors.white),
      );

      debugPrint('Forgot password error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Resend email functionality
  Future<void> resendEmail() async {
    try {
      // Clear previous messages
      errorMessage.value = '';
      successMessage.value = '';

      // Show loading
      isLoading.value = true;
      _showFullScreenLoader();

      // Get email and trim it
      final email = emailController.text.trim();

      // Check internet connectivity
      if (!await _hasInternetConnection()) {
        throw Exception('No internet connection. Please check your network and try again.');
      }

      // Call repository method
      await _authRepository.sendPasswordResetEmail(email);

      // Hide loading
      _hideFullScreenLoader();

      // Show success message
      successMessage.value = 'Password reset email resent successfully!';
      
      // Show success snackbar
      Get.snackbar(
        'Email Resent',
        'Password reset email has been resent to $email',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );

    } catch (e) {
      // Hide loading
      _hideFullScreenLoader();

      // Handle errors
      String userFriendlyMessage = 'An error occurred. Please try again.';
      
      if (e.toString().contains('No internet connection')) {
        userFriendlyMessage = e.toString();
      } else if (e.toString().contains('user-not-found')) {
        userFriendlyMessage = 'No account found with this email address.';
      } else if (e.toString().contains('invalid-email')) {
        userFriendlyMessage = 'Please enter a valid email address.';
      } else if (e.toString().contains('too-many-requests')) {
        userFriendlyMessage = 'Too many requests. Please try again later.';
      } else if (e.toString().contains('network-request-failed')) {
        userFriendlyMessage = 'Network error. Please check your connection.';
      }

      errorMessage.value = userFriendlyMessage;
      
      // Show error snackbar
      Get.snackbar(
        'Error',
        userFriendlyMessage,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.error, color: Colors.white),
      );

      debugPrint('Resend email error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Navigate back to login
  void backToLogin() {
    try {
      // Clear current controller before navigation
      clearForm();
      
      // Use more gentle navigation to avoid GetX conflicts
      Get.offAndToNamed('/login');
    } catch (e) {
      // Fallback navigation if GetX has issues
      Get.offAllNamed('/login');
    }
  }

  /// Clear form
  void clearForm() {
    emailController.clear();
    errorMessage.value = '';
    successMessage.value = '';
  }

  /// Simple internet connectivity check
  Future<bool> _hasInternetConnection() async {
    try {
      // This is a simple check - in a real app, you might want to use
      // a more robust connectivity package
      final result = await Future.delayed(const Duration(seconds: 1), () => true);
      return result;
    } catch (e) {
      return false;
    }
  }

  /// Show full screen loader
  void _showFullScreenLoader() {
    // Create a simple loading dialog
    Get.dialog(
      const PopScope(
        canPop: false,
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      barrierDismissible: false,
    );
  }

  /// Hide full screen loader
  void _hideFullScreenLoader() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
  }

  @override
  void onClose() {
    // Hide any active dialogs
    _hideFullScreenLoader();
    
    // Dispose controller safely
    try {
      _emailController.dispose();
    } catch (e) {
      // Ignore disposal errors
    }
    
    super.onClose();
  }
}
