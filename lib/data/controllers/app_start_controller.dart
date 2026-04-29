import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// App Start Controller for handling initial navigation logic
class AppStartController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GetStorage _storage = GetStorage();

  @override
  void onReady() {
    super.onReady();
    handleAppStart();
  }

  /// Handle app start navigation logic
  void handleAppStart() async {
    debugPrint('=== App Start Controller ===');
    debugPrint('Firebase.apps.length: ${Firebase.apps.length}');
    
    // Read isFirstTime from GetStorage (default = true)
    final bool isFirstTime = _storage.read('isFirstTime') ?? true;
    
    // Get current user from FirebaseAuth
    User? currentUser = _auth.currentUser;

    debugPrint('=== App Start Navigation Logic ===');
    debugPrint('isFirstTime: $isFirstTime');
    debugPrint('currentUser: ${currentUser?.email ?? 'null'}');

    // Navigation Logic
    if (isFirstTime) {
      debugPrint('Navigation: First time user -> Onboarding Screen');
      Get.offAllNamed('/onboarding');
    } else if (currentUser == null) {
      debugPrint('Navigation: Not logged in -> Login Screen');
      Get.offAllNamed('/login');
    } else {
      // User exists - reload to get latest state
      try {
        await currentUser.reload();
        debugPrint('Reloaded Firebase user state');
      } on FirebaseAuthException catch (e) {
        debugPrint('Firebase error reloading user: ${e.code} - ${e.message}');
        if (e.code == 'user-not-found' || e.code == 'user-disabled') {
          debugPrint('User was deleted/disabled - signing out');
          await _auth.signOut();
          Get.offAllNamed('/login');
          return;
        } else {
          debugPrint('Other Firebase error - signing out for safety');
          await _auth.signOut();
          Get.offAllNamed('/login');
          return;
        }
      } catch (e) {
        debugPrint('Unexpected error reloading user: $e');
        // If reload fails, sign out user to avoid inconsistent state
        await _auth.signOut();
        Get.offAllNamed('/login');
        return;
      }
      
      // Check email verification status after reload
      if (currentUser.emailVerified == false) {
        debugPrint('Navigation: User not verified -> Verify Email Screen');
        Get.offAllNamed('/verify-email');
      } else {
        debugPrint('Navigation: Logged in and verified user -> Main/Menu Screen');
        Get.offAllNamed('/menu');
      }
    }
  }

  /// Mark onboarding as complete
  void completeOnboarding() {
    _storage.write('isFirstTime', false);
    debugPrint('Onboarding completed. isFirstTime set to false.');
  }

  /// Check if this is first time
  bool get isFirstTime => _storage.read('isFirstTime') ?? true;

  /// Reset first time flag (for testing purposes)
  void resetFirstTime() {
    _storage.write('isFirstTime', true);
    debugPrint('First time flag reset for testing.');
  }
}
