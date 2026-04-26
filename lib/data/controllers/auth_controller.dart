import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

import '../services/auth_service.dart';
import '../repositories/user_repository.dart';
import '../repositories/auth_repository.dart';
import '../models/user_model.dart';
import 'login_controller.dart';

/// Authentication controller using GetX state management
class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final UserRepository _userRepository = Get.find<UserRepository>();
  final AuthRepository _authRepository = Get.find<AuthRepository>();

  AuthController() {
    // Dependencies are already initialized via Get.find
  }

  // Reactive state variables
  final RxBool _isLoading = false.obs;
  final RxBool _isLoggedIn = false.obs;
  final Rx<User?> _currentUser = Rx<User?>(null);
  final RxString _errorMessage = ''.obs;

  // Form-specific properties for signup
  final GlobalKey<FormState> signupFormKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController signupEmailController = TextEditingController();
  final TextEditingController signupPasswordController =
      TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final RxBool obscureSignupPassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;

  // Terms and conditions
  final RxBool acceptedTerms = false.obs;

  /// Getters for computed properties
  bool get isLoading => _isLoading.value;
  bool get isLoggedIn => _isLoggedIn.value;
  User? get user => _currentUser.value;
  String get error => _errorMessage.value;

  /// Sign in with email and password
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      debugPrint(' Starting sign in process...');
      debugPrint(' Email: $email');

      // Use signInWithEmailAndPassword to get user credential
      final userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Check if user credential is valid
      if (userCredential.user == null) {
        debugPrint('✅ User credential obtained: ${userCredential.user!.uid}');
        _errorMessage.value = 'Login failed: No user found';
        Get.snackbar(
          'Login Failed',
          'Invalid email or password',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      // Check email verification status
      final user = userCredential.user!;
      await user.reload(); // Force reload to get latest verification status

      debugPrint('📧 Email verification status: ${user.emailVerified}');
      _currentUser.value = user;
      _isLoggedIn.value = true;

      if (user.emailVerified == true) {
        Get.snackbar(
          'Welcome Back!',
          'Login successful',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
        // Navigate to menu screen if email is verified
        Get.offAllNamed('/menu');
      } else {
        Get.snackbar(
          'Login Successful',
          'Please verify your email to continue',
          backgroundColor: Colors.blue,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        // Navigate to verify-email if email is not verified
        Get.offAllNamed('/verify-email');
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

      _errorMessage.value = errorMessage;
      Get.snackbar(
        'Login Failed',
        errorMessage,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      _errorMessage.value = 'An unexpected error occurred';
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      _isLoading.value = false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      debugPrint('Firebase Auth signOut successful');
      await FirebaseAuth.instance.signOut();

      // Update controller state
      _currentUser.value = null;
      _isLoggedIn.value = false;

      Get.snackbar(
        'Signed Out',
        'You have been successfully signed out',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ FirebaseAuth error: ${e.code} - ${e.message}');
      _errorMessage.value = 'Failed to sign out';
      Get.snackbar(
        'Error',
        'Failed to sign out',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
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

      debugPrint(' Starting sign out process...');
      await FirebaseAuth.instance.signOut();

      // Update controller state
      _currentUser.value = null;
      _isLoggedIn.value = false;

      // Clear LoginController saved credentials
      if (Get.isRegistered<LoginController>()) {
        final loginController = Get.find<LoginController>();
        loginController.clearSavedCredentials();
      }

      // Show success message
      Get.snackbar(
        'Logged Out',
        'You have been successfully logged out',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      // Navigate to login screen and clear all previous routes
      Get.offAllNamed('/login');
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

  /// Delete user account completely (FirebaseAuth + Firestore)
  Future<void> deleteAccount() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        Get.snackbar(
          'Error',
          'No user account found',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      // Delete user document from Firestore
      try {
        debugPrint('Deleting user document from Firestore...');
        await _userRepository.deleteUserProfile(currentUser.uid);
      } catch (e) {
        // Continue with Firebase Auth deletion even if Firestore fails
      }

      // Delete user from Firebase Auth
      try {
        debugPrint('Deleting user from Firebase Auth...');
        await currentUser.delete();
      } catch (e) {
        // If deletion fails due to recent login, re-authenticate and try again
        if (e is FirebaseAuthException && e.code == 'requires-recent-login') {
          Get.snackbar(
            'Security Required',
            'Please log in again to delete your account',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
          );
          return;
        }
        rethrow;
      }

      // Update controller state
      _currentUser.value = null;
      _isLoggedIn.value = false;

      // Show success message
      Get.snackbar(
        'Account Deleted',
        'Your account has been permanently deleted',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );

      // Navigate to login screen and clear all previous routes
      Get.offAllNamed('/login');
    } catch (e) {
      String errorMessage = 'An error occurred during account deletion';

      if (e is FirebaseAuthException) {
        switch (e.code) {
          case 'requires-recent-login':
            errorMessage = 'Please log in again to delete your account';
            break;
          default:
            errorMessage = e.message ?? 'An unknown error occurred';
        }
      }

      _errorMessage.value = errorMessage;
      Get.snackbar(
        'Error',
        errorMessage,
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

      await _authService.resetPassword(email);

      Get.snackbar(
        'Reset Email Sent',
        'Password reset email has been sent to your email address',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      _errorMessage.value = e.toString();
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      debugPrint('Reset password error: $e');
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
  void submitLogin() {
    if (formKey.currentState?.validate() ?? false) {
      // Get form data from controllers
      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      // Call signIn method
      signIn(email: email, password: password);
    }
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

      debugPrint(' Starting sign up process...');
      debugPrint(' Email: $email');

      // Add small delay to avoid too-many-requests
      await Future.delayed(const Duration(seconds: 1));

      User? currentUser;
      String errorMessage = '';

      // Try to create Firebase user
      try {
        final result = await _authService.signUp(
          email: email,
          password: password,
        );

        if (result == null) {
          //progress is success
          currentUser = _authService.currentUser;

          debugPrint('❌ currentUser is null after signup - reloading...');
          if (currentUser == null) {
            await FirebaseAuth.instance.currentUser?.reload();
            currentUser = _authService.currentUser;
          }

          if (currentUser != null) {
            final userModel = UserModel.fromFirebaseUserForSignup(
              uid: currentUser.uid,
              email: currentUser.email!,
              displayName: name,
            );

            await _userRepository
                .createUserProfile(userModel); //create currentuser in firestore

            // Update current user in controller
            _currentUser.value = currentUser;
            _isLoggedIn.value = true;
          }
        } else {
          errorMessage = result;
        }
      } catch (e) {
        if (e is FirebaseAuthException) {
          if (e.code == 'email-already-in-use' ||
              e.code == 'too-many-requests') {
            errorMessage = e.message ?? 'An error occurred';
            // Don't set signupSuccessful = false, continue to verify screen
          } else {
            rethrow;
          }
        } else {
          rethrow;
        }
      }

      // Send email verification (non-blocking)
      try {
        debugPrint('Sending email verification...');
        if (currentUser != null) {
          await currentUser.sendEmailVerification();
        }
      } catch (e) {
        // Don't block navigation even if email verification fails
      }

      // Always navigate to verify screen
      if (errorMessage.isNotEmpty) {
        Get.snackbar(
          'Info',
          errorMessage,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar(
          'Verification Email Sent',
          'Please check your email to verify your account',
          backgroundColor: Colors.blue,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
      }

      // Navigate to verify-email screen regardless of errors
      Get.offAllNamed('/verify-email');
    } catch (e) {
      debugPrint('Signup error: $e');
      String errorMessage = 'An error occurred during signup';
      String snackbarTitle = 'Error';

      // Handle specific Firebase Auth errors
      if (e is FirebaseAuthException) {
        switch (e.code) {
          case 'weak-password':
            errorMessage =
                'Password is too weak. Please choose a stronger password.';
            snackbarTitle = 'Weak Password';
            break;
          case 'invalid-email':
            errorMessage = 'Please enter a valid email address.';
            snackbarTitle = 'Invalid Email';
            break;
          default:
            errorMessage = e.message ?? 'An unknown error occurred';
        }
      } else if (e is FirebaseException) {
        errorMessage = 'Firebase error: ${e.message}';
        snackbarTitle = 'Firebase Error';
      }

      _errorMessage.value = errorMessage;
      Get.snackbar(
        snackbarTitle,
        errorMessage,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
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
  void toggleSignupPasswordVisibility() =>
      obscureSignupPassword.value = !obscureSignupPassword.value;

  /// Toggle confirm password visibility
  void toggleConfirmPasswordVisibility() =>
      obscureConfirmPassword.value = !obscureConfirmPassword.value;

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

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      debugPrint('Starting Google Sign-In process...');

      // Use AuthRepository for Google Sign-In
      final UserCredential userCredential =
          await _authRepository.signInWithGoogle();

      final User? user = userCredential.user;
      if (user != null) {
        debugPrint('Firebase sign-in successful: ${user.uid}');

        // Update controller state
        _currentUser.value = user;
        _isLoggedIn.value = true;

        // Check if this is first-time login (no user document in Firestore)
        try {
          final userDoc = await _userRepository.getUserById(user.uid);

          if (userDoc == null) {
            // First-time login - create user document
            debugPrint('First-time Google login - creating user document');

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
            debugPrint('User document created successfully');
          } else {
            debugPrint('Existing user - user document found');
          }
        } catch (e) {
          debugPrint('Error checking/creating user document: $e');
          // Continue with sign-in even if Firestore fails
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
      debugPrint('Error during Google Sign-In: $e');
      String errorMessage = 'An error occurred during Google Sign-In';
      String snackbarTitle = 'Google Sign-In Failed';

      // Handle specific AuthException errors
      if (e is AuthException) {
        switch (e.code) {
          case 'cancelled':
            errorMessage = 'You cancelled the Google Sign-In process';
            snackbarTitle = 'Sign-In Cancelled';
            break;
          case 'user-disabled':
            errorMessage = 'This account has been disabled';
            break;
          case 'operation-not-allowed':
            errorMessage = 'Google Sign-In is not enabled';
            break;
          case 'account-exists-with-different-credential':
            errorMessage =
                'An account already exists with the same email but different sign-in method';
            break;
          case 'invalid-credential':
            errorMessage = 'Invalid Google credentials';
            break;
          default:
            errorMessage = e.message;
        }
      } else {
        errorMessage = 'An unexpected error occurred';
      }

      _errorMessage.value = errorMessage;
      Get.snackbar(
        snackbarTitle,
        errorMessage,
        backgroundColor:
            snackbarTitle == 'Sign-In Cancelled' ? Colors.orange : Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      _isLoading.value = false;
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
}
