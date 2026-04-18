import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

import '../services/auth_service.dart';
import '../repositories/user_repository.dart';
import '../models/user_model.dart';

/// Authentication controller using GetX state management
class AuthController extends GetxController {
  final AuthService _authService = AuthService();
  final UserRepository _userRepository = UserRepository();

  // Reactive state variables
  final RxBool _isLoading = false.obs;
  final RxBool _isLoggedIn = false.obs;
  final Rx<User?> _currentUser = Rx<User?>(null);
  final RxString _errorMessage = ''.obs;

  // Form-specific properties for signup
  final GlobalKey<FormState> signupFormKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController signupEmailController = TextEditingController();
  final TextEditingController signupPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final RxBool obscureSignupPassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;
  
  // Terms and conditions
  final RxBool acceptedTerms = false.obs;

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

  /// Logout with confirmation dialog
  Future<void> logout() async {
    // Show confirmation dialog
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _performLogout();
    }
  }

  /// Perform the actual logout operation
  Future<void> _performLogout() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';
      
      debugPrint('Starting logout process...');
      
      // Call Firebase Auth signOut
      await FirebaseAuth.instance.signOut();
      
      debugPrint('Firebase Auth signOut successful');
      
      // Update controller state
      _currentUser.value = null;
      _isLoggedIn.value = false;
      
      // Show success message
      Get.snackbar(
        'Logged Out',
        'You have been successfully logged out',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
      
      debugPrint('Navigating to login screen...');
      
      // Navigate to login screen and clear all previous routes
      Get.offAllNamed('/login');
      
      debugPrint('Logout completed successfully');
      
    } catch (e) {
      debugPrint('Logout error: $e');
      _errorMessage.value = 'An error occurred during logout';
      Get.snackbar(
        'Error',
        'Failed to logout. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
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

  /// Submit signup form
  void submit() {
    if (signupFormKey.currentState?.validate() ?? false) {
      // Check if terms are accepted
      if (!acceptedTerms.value) {
        Get.snackbar(
          'Terms Required',
          'Please accept the terms and conditions',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return;
      }
      
      // Get form data from controllers
      final name = nameController.text.trim();
      final email = signupEmailController.text.trim();
      final password = signupPasswordController.text.trim();
      
      // Call signUp method
      signUp(name: name, email: email, password: password);
    }
  }

  /// Sign up with email and password
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';
      
      debugPrint('🔥 Starting signup process...');
      debugPrint('📧 Email: $email');
      debugPrint('👤 Name: $name');
      
      // Call signUp method from AuthService
      final result = await _authService.signUp(
        email: email,
        password: password,
      );
      
      if (result != null) {
        debugPrint('❌ Firebase Auth error: $result');
        _errorMessage.value = result;
        Get.snackbar(
          'Error',
          result,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return;
      }
      
      debugPrint('✅ Firebase Auth successful!');
      
      // Create user model and save to Firestore
      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        debugPrint('👤 Current user: ${currentUser.uid}');
        
        final userModel = UserModel.fromFirebaseUserForSignup(
          uid: currentUser.uid,
          email: currentUser.email!,
          displayName: name,
        );
        
        debugPrint('💾 Saving user to Firestore...');
        await _userRepository.createUserProfile(userModel);
        debugPrint('✅ User saved to Firestore!');
        
        // Update current user in controller
        _currentUser.value = currentUser;
        _isLoggedIn.value = true;
        
        Get.snackbar(
          'Success',
          'Account created successfully!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        
        // Navigate to login screen
        Get.offAllNamed('/login');
      } else {
        debugPrint('❌ No current user after signup!');
      }
    } catch (e) {
      debugPrint('💥 Signup error: $e');
      _errorMessage.value = 'An error occurred during signup';
      Get.snackbar(
        'Error',
        'An error occurred during signup',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      _isLoading.value = false;
    }
  }

  /// Validate signup name
  String? validateSignupName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your name';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  /// Validate signup email
  String? validateSignupEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  /// Validate signup password
  String? validateSignupPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  /// Validate confirm password
  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != signupPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Toggle signup password visibility
  void toggleSignupPasswordVisibility() => obscureSignupPassword.value = !obscureSignupPassword.value;

  /// Toggle confirm password visibility
  void toggleConfirmPasswordVisibility() => obscureConfirmPassword.value = !obscureConfirmPassword.value;

  /// Toggle accepted terms
  void toggleAcceptTerms(bool? value) => acceptedTerms.value = value ?? false;

  /// Build privacy policy recognizer
  TapGestureRecognizer buildPrivacyRecognizer() {
    return TapGestureRecognizer()
      ..onTap = () {
        // Navigate to privacy policy
        Get.toNamed('/privacy-policy');
      };
  }

  /// Build terms of use recognizer
  TapGestureRecognizer buildTermsRecognizer() {
    return TapGestureRecognizer()
      ..onTap = () {
        // Navigate to terms of use
        Get.toNamed('/terms-of-use');
      };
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
