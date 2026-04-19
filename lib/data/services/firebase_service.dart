import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';
import '../repositories/category_repository.dart';
import '../repositories/brand_repository.dart';
import '../repositories/product_repository.dart';
import '../services/local_storage_service.dart';

/// Firebase service for managing Firebase initialization and dependencies
class FirebaseService extends GetxService {
  static FirebaseService get instance => Get.find<FirebaseService>();

  late final AuthRepository _authRepository;
  late final UserRepository _userRepository;
  late final CategoryRepository _categoryRepository;
  late final BrandRepository _brandRepository;
  late final ProductRepository _productRepository;
  late final LocalStorageService _localStorage;

  bool _isInitialized = false;

  /// Getters for repositories
  AuthRepository get auth => _authRepository;
  UserRepository get user => _userRepository;
  CategoryRepository get category => _categoryRepository;
  BrandRepository get brand => _brandRepository;
  ProductRepository get product => _productRepository;
  LocalStorageService get storage => _localStorage;

  @override
  Future<void> onInit() async {
    super.onInit();
    
    // Prevent re-initialization
    if (_isInitialized) {
      debugPrint('FirebaseService already initialized - skipping');
      return;
    }
    
    await _initializeServices();
    _isInitialized = true;
    debugPrint('FirebaseService initialized successfully');
  }

  /// Initialize all Firebase services
  Future<void> _initializeServices() async {
    try {
      // Firebase is initialized by Firebase.initializeApp() in main.dart
      // This service only needs to initialize repositories and local storage

      // Initialize local storage first
      _localStorage = LocalStorageService.instance;
      await _localStorage.init();

      // Initialize repositories
      _authRepository = AuthRepository();
      _userRepository = UserRepository();
      _categoryRepository = CategoryRepository();
      _brandRepository = BrandRepository();
      _productRepository = ProductRepository();

      // Set up auth state listener
      _setupAuthStateListener();

    } catch (e) {
      debugPrint('Error initializing Firebase services: $e');
      rethrow;
    }
  }

  /// Set up authentication state listener - ONLY update internal state, NO navigation
  void _setupAuthStateListener() {
    _authRepository.userStream.listen((user) async {
      if (user != null) {
        // User signed in - handle sign in without forcing logout
        _handleUserSignIn(user);
      } else {
        // User signed out
        _handleUserSignOut();
      }
    });
  }

  /// Handle user sign in
  void _handleUserSignIn(User user) async {
    try {
      // Check if user document exists before updating
      final userDocExists = await _userRepository.userExists(user.uid);
      if (userDocExists) {
        // Update last login time in background
        unawaited(_userRepository.updateLastLogin());
        
        // Load user-specific data in background
        unawaited(_loadUserData());
      } else {
        debugPrint('User document does not exist - skipping login updates');
      }
    } catch (e) {
      debugPrint('Error handling user sign in: $e');
    }
  }

  /// Handle user sign out
  void _handleUserSignOut() async {
    try {
      // Clear user-specific data
      await _clearUserData();
    } catch (e) {
      debugPrint('Error handling user sign out: $e');
    }
  }

  /// Load user-specific data
  Future<void> _loadUserData() async {
    try {
      // Load categories and brands (cached data)
      await _categoryRepository.getAllCategories();
      await _brandRepository.getAllBrands();
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  /// Clear user-specific data
  Future<void> _clearUserData() async {
    try {
      // Clear local storage user session
      await _localStorage.clearUserSession();
      
      // Clear repository caches
      _categoryRepository.clearCache();
      _brandRepository.clearCache();
      _productRepository.clearCache();
    } catch (e) {
      debugPrint('Error clearing user data: $e');
    }
  }

  /// Preload essential data for better performance
  Future<void> preloadEssentialData() async {
    try {
      // Load categories and brands in parallel with timeout
      await Future.wait([
        _categoryRepository.getAllCategories().timeout(
          const Duration(seconds: 10),
          onTimeout: () => throw TimeoutException('Categories loading timeout'),
        ),
        _brandRepository.getAllBrands().timeout(
          const Duration(seconds: 10),
          onTimeout: () => throw TimeoutException('Brands loading timeout'),
        ),
      ]);
      debugPrint('Essential data preloaded successfully');
    } on TimeoutException catch (e) {
      debugPrint('Timeout during data preloading: $e');
      // Continue without preloaded data - app will load data on demand
    } catch (e) {
      debugPrint('Error preloading essential data: $e');
      // Continue without preloaded data - app will load data on demand
    }
  }

  /// Check if Firebase is properly initialized
  bool get isFirebaseInitialized {
    try {
      return FirebaseAuth.instance.currentUser != null || true;
    } catch (e) {
      return false;
    }
  }

  /// Get current user
  User? get currentUser => _authRepository.currentUser;

  /// Check if user is authenticated
  bool get isAuthenticated => _authRepository.isAuthenticated;

  /// Sign out user
  Future<void> signOut() async {
    await _authRepository.signOut();
  }

  /// Delete user account
  Future<void> deleteAccount() async {
    await _userRepository.deleteUserAccount();
  }

  /// Refresh user data
  Future<void> refreshUserData() async {
    if (isAuthenticated) {
      await _loadUserData();
    }
  }

  /// Clear all caches
  Future<void> clearAllCaches() async {
    _categoryRepository.clearCache();
    _brandRepository.clearCache();
    _productRepository.clearCache();
    await _localStorage.clearCache();
  }

  /// Get app initialization status
  RxBool get isInitialized => isFirebaseInitialized.obs;
}
