import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';

/// Authentication controller using GetX state management
class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  // Reactive state variables
  final RxBool _isLoading = false.obs;
  final RxBool _isLoggedIn = false.obs;
  final Rx<User?> _currentUser = Rx<User?>(null);
  final RxString _errorMessage = ''.obs;

  /// Getters for computed properties
  bool get isLoading => _isLoading.value;
  bool get isLoggedIn => _isLoggedIn.value;
  User? get user => _currentUser.value;
  String get error => _errorMessage.value;

  @override
  void onInit() {
    super.onInit();
    
    // Listen to auth state changes
    _authService.authStateChanges.listen((user) {
      _currentUser.value = user;
      _isLoggedIn.value = user != null;
      
      // Navigate based on auth state
      if (user != null) {
        // User is logged in - navigate to main menu
        if (Get.currentRoute == '/login' || Get.currentRoute == '/signup') {
          Get.offAllNamed('/menu');
        }
      } else {
        // User is logged out - navigate to login
        if (Get.currentRoute != '/login' && Get.currentRoute != '/signup') {
          Get.offAllNamed('/login');
        }
      }
    });
  }

  /// Sign up with email and password
  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';
      
      final result = await _authService.signUp(
        email: email,
        password: password,
      );
      
      if (result != null) {
        _errorMessage.value = result;
        Get.snackbar(
          'Error',
          result,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar(
          'Success',
          'Account created! Please check your email for verification.',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } finally {
      _isLoading.value = false;
    }
  }

  /// Sign in with email and password
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';
      
      final result = await _authService.signIn(
        email: email,
        password: password,
      );
      
      if (result != null) {
        _errorMessage.value = result;
        Get.snackbar(
          'Login Failed',
          result,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar(
          'Welcome!',
          'Login successful',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      }
    } finally {
      _isLoading.value = false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      _isLoading.value = true;
      
      await _authService.signOut();
      
      Get.snackbar(
        'Signed Out',
        'You have been successfully signed out',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } finally {
      _isLoading.value = false;
    }
  }

  /// Send email verification
  Future<void> sendEmailVerification() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';
      
      final result = await _authService.sendEmailVerification();
      
      if (result != null) {
        _errorMessage.value = result;
        Get.snackbar(
          'Error',
          result,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar(
          'Verification Sent',
          'Please check your email for verification link',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } finally {
      _isLoading.value = false;
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';
      
      final result = await _authService.resetPassword(email);
      
      if (result != null) {
        _errorMessage.value = result;
        Get.snackbar(
          'Error',
          result,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar(
          'Reset Email Sent',
          'Please check your email for password reset instructions',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } finally {
      _isLoading.value = false;
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage.value = '';
  }

  /// Check if current user is email verified
  bool get isEmailVerified {
    return _currentUser.value?.emailVerified ?? false;
  }

  /// Remember me functionality
  final RxBool _rememberMe = false.obs;
  bool get rememberMe => _rememberMe.value;
  void toggleRememberMe(bool? value) => _rememberMe.value = value ?? false;

  // Form-specific properties for LoginScreen
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final RxBool obscurePassword = true.obs;

  /// Toggle password visibility
  void toggleObscure() => obscurePassword.value = !obscurePassword.value;

  /// Validate email
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  /// Validate password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  /// Submit login form
  void submit() {
    if (formKey.currentState?.validate() ?? false) {
      // Get email and password from controllers
      final email = emailController.text.trim();
      final password = passwordController.text.trim();
      
      // Call signIn method from AuthService
      signIn(email: email, password: password);
    }
  }

  /// Forgot password functionality
  void forgotPassword() {
    Get.toNamed('/forgot-password');
  }

  /// Sign in with Google (placeholder for future implementation)
  void signInWithGoogle() {
    Get.snackbar(
      'Coming Soon',
      'Google Sign-In will be available soon',
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  /// Sign in with Facebook (placeholder for future implementation)
  void signInWithFacebook() {
    Get.snackbar(
      'Coming Soon',
      'Facebook Sign-In will be available soon',
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }
}
