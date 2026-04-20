import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

/// Login controller for secure login with Remember Me functionality
class LoginController extends GetxController {
  // Form controllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  
  // Reactive state variables
  final RxBool isPasswordVisible = false.obs;
  final RxBool rememberMe = false.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  
  // Storage keys
  static const String _emailKey = 'user_email';
  static const String _passwordKey = 'user_password';
  static const String _rememberMeKey = 'remember_me';
  
  @override
  void onInit() {
    super.onInit();
    _loadSavedCredentials();
  }
  
  /// Load saved credentials from GetStorage
  void _loadSavedCredentials() {
    final box = GetStorage();
    final savedEmail = box.read<String>(_emailKey);
    final savedPassword = box.read<String>(_passwordKey);
    final savedRememberMe = box.read<bool>(_rememberMeKey) ?? false;
    
    if (savedEmail != null && savedPassword != null) {
      emailController.text = savedEmail;
      passwordController.text = savedPassword;
      rememberMe.value = savedRememberMe;
    }
  }
  
  /// Save credentials to GetStorage
  void _saveCredentials(String email, String password, bool remember) {
    final box = GetStorage();
    if (remember) {
      box.write(_emailKey, email);
      box.write(_passwordKey, password);
      box.write(_rememberMeKey, true);
    } else {
      box.remove(_emailKey);
      box.remove(_passwordKey);
      box.remove(_rememberMeKey);
    }
  }
  
  /// Toggle password visibility
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }
  
  /// Toggle remember me
  void toggleRememberMe(bool? value) {
    rememberMe.value = value ?? !rememberMe.value;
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
  
  /// Login function
  Future<void> login() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      // Validate form
      if (emailController.text.isEmpty || passwordController.text.isEmpty) {
        errorMessage.value = 'Please fill in all fields';
        isLoading.value = false;
        return;
      }
      
      // Call FirebaseAuth signIn
      final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      
      // Check email verification status
      final user = userCredential.user;
      if (user != null) {
        await user.reload();
        
        if (user.emailVerified == true) {
          // Save credentials if remember me is checked
          _saveCredentials(
            emailController.text.trim(),
            passwordController.text,
            rememberMe.value,
          );
          
          Get.snackbar(
            'Welcome Back!',
            'Login successful',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
          );
          
          // Navigate to home
          Get.offAllNamed('/menu');
        } else {
          Get.snackbar(
            'Login Successful',
            'Please verify your email to continue',
            backgroundColor: Colors.blue,
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
          );
          
          // Navigate to verify email
          Get.offAllNamed('/verify-email');
        }
      }
      
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'An error occurred during login';
      
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No user found with this email';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many failed attempts. Please try again later';
          break;
        default:
          errorMessage = e.message ?? 'An unknown error occurred';
      }
      
      this.errorMessage.value = errorMessage;
      Get.snackbar(
        'Login Failed',
        errorMessage,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      errorMessage.value = 'An unexpected error occurred';
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  /// Clear saved credentials
  void clearSavedCredentials() {
    final box = GetStorage();
    box.remove(_emailKey);
    box.remove(_passwordKey);
    box.remove(_rememberMeKey);
    rememberMe.value = false;
  }
}
