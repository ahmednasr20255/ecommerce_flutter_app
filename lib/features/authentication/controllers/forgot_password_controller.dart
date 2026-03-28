import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/validators.dart';

class ForgotPasswordController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();

  String? validateEmail(String? value) {
    final required = Validators.requiredField(value, message: 'Email required');
    if (required != null) return required;
    if (!Validators.isEmail(value!)) return 'Enter a valid email';
    return null;
  }

  void sendResetEmail() {
    final isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    Get.snackbar(
      'Password Reset',
      'If this email exists, a reset link was sent.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
    Get.toNamed('/reset-password');
  }

  void resendEmail() {
    Get.snackbar(
      'Password Reset',
      'Reset email resent.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}

