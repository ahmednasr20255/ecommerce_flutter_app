import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

import '../services/auth_service.dart';
import '../repositories/user_repository.dart';
import '../models/user_model.dart';

/// Login controller for secure login with Remember Me functionality
class LoginController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final UserRepository _userRepository = Get.find<UserRepository>();
  final GetStorage _storage = GetStorage();

  // Form controllers with null safety
  TextEditingController? _emailController;
  TextEditingController? _passwordController;

  // Getters for controllers with null safety
  TextEditingController get emailController => _emailController ??= TextEditingController();

  TextEditingController get passwordController => _passwordController ??= TextEditingController();

  // Reactive state variables
  final RxBool isPasswordVisible = false.obs;
  final RxBool rememberMe = false.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isControllersInitialized = false.obs;

  // Storage keys
  static const String _emailKey = 'remembered_email';
  static const String _passwordKey = 'remembered_password';
  static const String _rememberMeKey = 'remember_me';

  @override
  void onInit() {
    super.onInit();
    // Always create fresh instances
    _initializeControllers();
    _loadSavedCredentials();
  }

  /// Initialize text controllers safely
  void _initializeControllers() {
    // Dispose existing controllers if any
    _emailController?.dispose();
    _passwordController?.dispose();
    
    // Create fresh instances
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    
    // Update reactive state
    isControllersInitialized.value = true;
  }

  /// Manual cleanup for safe recreation (call before navigation if needed)
  void cleanupControllers() {
    _emailController?.dispose();
    _passwordController?.dispose();
    _emailController = null;
    _passwordController = null;
    isControllersInitialized.value = false;
  }

  /// Reinitialize controllers after cleanup
  void reinitializeControllers() {
    _initializeControllers();
  }

  @override
  void onReady() {
    super.onReady();
    // Check if user is already logged in
    if (_authService.currentUser != null) {
      Get.offAllNamed('/menu');
    }
  }

  /// Toggle password visibility
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  /// Toggle remember me
  void toggleRememberMe(bool? value) {
    rememberMe.value = value ?? false;
    _storage.write(_rememberMeKey, rememberMe.value);
  }

  /// Login with email and password
  Future<void> login() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      // Validate inputs
      if (email.isEmpty) {
        errorMessage.value = 'Please enter your email';
        return;
      }
      if (password.isEmpty) {
        errorMessage.value = 'Please enter your password';
        return;
      }

      // Attempt login using AuthService
      final error = await _authService.signIn(
        email: email,
        password: password,
      );

      if (error != null) {
        errorMessage.value = error;
        return;
      }

      // Login successful
      final user = _authService.currentUser;
      if (user != null) {
        // Save credentials if remember me is checked
        if (rememberMe.value) {
          _saveCredentials(email, password);
        } else {
          _clearSavedCredentials();
        }

        // Check if user document exists
        try {
          final userDoc = await _userRepository.getUserById(user.uid);
          
          if (userDoc == null) {
            // First-time login - create user document
            final newUser = UserModel(
              id: user.uid,
              email: user.email ?? '',
              displayName: user.displayName ?? 'User',
              photoURL: user.photoURL,
              emailVerified: user.emailVerified,
              createdAt: DateTime.now(),
              lastLoginAt: DateTime.now(),
            );

            await _userRepository.createUserProfile(newUser);
          }
        } catch (e) {
          debugPrint('Error checking/creating user document: $e');
        }

        // Navigate to home
        Get.offAllNamed('/menu');
      }

    } catch (e) {
      errorMessage.value = 'An unexpected error occurred';
      debugPrint('Login error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Use AuthService for Google Sign-In
      final error = await _authService.signInWithGoogle();

      if (error != null) {
        errorMessage.value = error;
        return;
      }

      // Sign-In successful
      final user = _authService.currentUser;
      if (user != null) {
        // Check if user document exists
        try {
          final userDoc = await _userRepository.getUserById(user.uid);
          
          if (userDoc == null) {
            // First-time login - create user document
            final newUser = UserModel(
              id: user.uid,
              email: user.email ?? '',
              displayName: user.displayName ?? 'Google User',
              photoURL: user.photoURL,
              emailVerified: user.emailVerified,
              createdAt: DateTime.now(),
              lastLoginAt: DateTime.now(),
            );

            await _userRepository.createUserProfile(newUser);
          }
        } catch (e) {
          debugPrint('Error checking/creating user document: $e');
        }

        // Show success message
        Get.snackbar(
          'Welcome!',
          'Google Sign-In successful',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );

        // Navigate to home
        Get.offAllNamed('/menu');
      }

    } catch (e) {
      errorMessage.value = 'An unexpected error occurred';
      debugPrint('Google Sign-In error: $e');
    } finally {
      isLoading.value = false;
    }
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

  /// Forgot password
  void forgotPassword() {
    Get.toNamed('/forgot-password');
  }

  /// Save credentials to GetStorage
  void _saveCredentials(String email, String password) {
    _storage.write(_emailKey, email);
    _storage.write(_passwordKey, password);
    _storage.write(_rememberMeKey, true);
    debugPrint('Credentials saved successfully');
  }

  /// Load saved credentials from GetStorage
  void _loadSavedCredentials() {
    final savedEmail = _storage.read(_emailKey);
    final savedPassword = _storage.read(_passwordKey);
    final shouldRemember = _storage.read(_rememberMeKey) ?? false;

    if (shouldRemember && savedEmail != null && savedPassword != null) {
      emailController.text = savedEmail;
      passwordController.text = savedPassword;
      rememberMe.value = true;
      debugPrint('Credentials loaded successfully');
    }
  }

  /// Clear saved credentials
  void _clearSavedCredentials() {
    _storage.remove(_emailKey);
    _storage.remove(_passwordKey);
    _storage.remove(_rememberMeKey);
    debugPrint('Saved credentials cleared');
  }

  /// Public method to clear saved credentials (for logout)
  void clearSavedCredentials() {
    _clearSavedCredentials();
    rememberMe.value = false;
  }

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

  /// Clear form
  void clearForm() {
    emailController.clear();
    passwordController.clear();
    errorMessage.value = '';
  }

  @override
  void onClose() {
    // Dispose controllers safely
    _emailController?.dispose();
    _passwordController?.dispose();
    
    // Set to null to prevent accidental access
    _emailController = null;
    _passwordController = null;
    
    // Update reactive state
    isControllersInitialized.value = false;
    
    super.onClose();
  }
}
