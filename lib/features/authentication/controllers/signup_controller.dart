import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/validators.dart';

class SignupController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final userNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  final obscurePassword = true.obs;
  final acceptedTerms = false.obs;

  String? validateRequired(String? value, String label) {
    return Validators.requiredField(value, message: '$label required');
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

  String? validateEmail(String? value) {
    final required = Validators.requiredField(value, message: 'Email required');
    if (required != null) return required;
    if (!Validators.isEmail(value!)) return 'Enter a valid email';
    return null;
  }

  String? validatePhone(String? value) {
    final required =
        Validators.requiredField(value, message: 'Phone number required');
    if (required != null) return required;
    if (!Validators.isPhone(value!)) return 'Enter a valid phone';
    return null;
  }

  String? validatePassword(String? value) {
    final required =
        Validators.requiredField(value, message: 'Password required');
    if (required != null) return required;
    return Validators.minLength(value, 6, message: 'Min 6 characters');
  }

  void toggleObscure() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleAcceptTerms(bool? value) {
    if (value == null) return;
    acceptedTerms.value = value;
  }

  void submit() {
    final isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    if (!acceptedTerms.value) {
      Get.snackbar(
        'Terms',
        'Please accept the privacy policy and terms of use',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return;
    }
    Get.snackbar(
      'Sign Up',
      'Account created (demo)',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  TapGestureRecognizer buildPrivacyRecognizer() {
    return TapGestureRecognizer()
      ..onTap = () {
        Get.snackbar(
          'Privacy Policy',
          'Open privacy policy (demo)',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      };
  }

  TapGestureRecognizer buildTermsRecognizer() {
    return TapGestureRecognizer()
      ..onTap = () {
        Get.snackbar(
          'Terms of Use',
          'Open terms of use (demo)',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      };
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    userNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
