import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/controllers/auth_controller.dart';

class VerifyEmailController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isChecking = false.obs;
  Timer? _verificationTimer;
  late AuthController _authController;

  @override
  void onInit() {
    super.onInit();
    _authController = Get.find<AuthController>();
    debugPrint('VerifyEmailController initialized');
    _startVerificationTimer();
  }

  @override
  void onClose() {
    _verificationTimer?.cancel();
    debugPrint('VerifyEmailController disposed');
    super.onClose();
  }

  /// Start periodic timer to check email verification status
  void _startVerificationTimer() {
    debugPrint('Starting email verification timer...');
    _verificationTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      await _checkEmailVerificationStatus();
    });
  }

  /// Check if email is verified
  Future<void> _checkEmailVerificationStatus() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        debugPrint('No user found - cancelling verification timer');
        _verificationTimer?.cancel();
        Get.offAllNamed('/login');
        return;
      }
      
      // Reload user to get latest verification status
      await user.reload();
      
      if (user.emailVerified == true) {
        debugPrint('Email verified! Navigating to home...');
        _verificationTimer?.cancel();
        
        // Show success message
        Get.snackbar(
          'Email Verified',
          'Your email has been verified successfully!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        
        // Navigate to home screen
        Get.offAllNamed('/menu');
      }
    } catch (e) {
      debugPrint('Error checking email verification: $e');
    }
  }

  /// Resend verification email
  Future<void> resendVerificationEmail() async {
    if (isLoading.value) return;
    
    try {
      isLoading.value = true;
      debugPrint('Resending verification email...');
      
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
        
        Get.snackbar(
          'Email Sent',
          'Verification email has been resent. Please check your inbox.',
          backgroundColor: Colors.blue,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
        
        debugPrint('Verification email resent successfully');
      } else if (user?.emailVerified == true) {
        Get.snackbar(
          'Already Verified',
          'Your email is already verified!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        
        // Navigate to home if already verified
        Get.offAllNamed('/menu');
      }
    } catch (e) {
      debugPrint('Error resending verification email: $e');
      Get.snackbar(
        'Error',
        'Failed to resend verification email',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Check verification manually
  Future<void> checkVerificationManually() async {
    if (isChecking.value) return;
    
    try {
      isChecking.value = true;
      debugPrint('Checking email verification manually...');
      
      await _checkEmailVerificationStatus();
      
      if (FirebaseAuth.instance.currentUser?.emailVerified == false) {
        Get.snackbar(
          'Not Verified',
          'Your email is not verified yet. Please check your inbox and click the verification link.',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      }
    } catch (e) {
      debugPrint('Error checking verification manually: $e');
      Get.snackbar(
        'Error',
        'Failed to check verification status',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isChecking.value = false;
    }
  }

  /// Logout from current account
  Future<void> logout() async {
    try {
      debugPrint('Logging out from verify email screen...');
      await _authController.logout();
    } catch (e) {
      debugPrint('Error logging out: $e');
    }
  }
}

