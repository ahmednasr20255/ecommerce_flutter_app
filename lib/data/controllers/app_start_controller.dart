import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// App Start Controller for handling initial navigation logic
class AppStartController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GetStorage _storage = GetStorage();

  @override
  void onReady() {
    super.onReady();
    _handleAppStart();
  }

  /// Handle app start navigation logic
  void _handleAppStart() {
    // Read isFirstTime from GetStorage (default = true)
    final bool isFirstTime = _storage.read('isFirstTime') ?? true;
    
    // Get current user from FirebaseAuth
    final User? currentUser = _auth.currentUser;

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
      debugPrint('Navigation: Logged in user -> Main/Menu Screen');
      Get.offAllNamed('/menu');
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
