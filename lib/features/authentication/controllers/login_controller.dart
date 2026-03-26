import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/validators.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final rememberMe = true.obs;
  final obscurePassword = true.obs;

  String? validateEmail(String? value) {
    final required = Validators.requiredField(value, message: 'Email required');
    if (required != null) return required;
    if (!Validators.isEmail(value!)) return 'Enter a valid email';
    return null;
  }

  String? validatePassword(String? value) {
    final required =
        Validators.requiredField(value, message: 'Password required');
    if (required != null) return required;
    return Validators.minLength(value, 6, message: 'Min 6 characters');
  }

  void toggleRememberMe(bool? value) {
    if (value == null) return;
    rememberMe.value = value;
  }

  void toggleObscure() {
    obscurePassword.value = !obscurePassword.value;
  }

  void submit() {
    final isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    // TODO: hook to auth service/repository.
    Get.snackbar(
      'Sign In',
      'Logged in (demo)',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  void goToCreateAccount() {
    // TODO: navigate to Sign Up when available.
    Get.snackbar(
      'Create Account',
      'Not implemented yet',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  void forgotPassword() {
    // TODO: navigate to Forgot Password flow when available.
    Get.snackbar(
      'Forgot Password',
      'Not implemented yet',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  void signInWithGoogle() {
    Get.snackbar(
      'Google',
      'Not implemented yet',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  void signInWithFacebook() {
    Get.snackbar(
      'Facebook',
      'Not implemented yet',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

