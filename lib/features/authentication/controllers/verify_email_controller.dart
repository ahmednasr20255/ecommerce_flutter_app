import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VerifyEmailController extends GetxController {
  final isLoading = false.obs;

  Future<void> resendEmail() async {
    if (isLoading.value) return;
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 800));
    isLoading.value = false;
    Get.snackbar(
      'Verification',
      'Verification email sent.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  Future<void> checkVerification() async {
    if (isLoading.value) return;
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 600));
    isLoading.value = false;
    Get.toNamed('/success');
  }
}

