import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../models/user_model.dart';
import '../services/cloudinary_service.dart';
import '../../core/constants/cloudinary_constants.dart';
import 'firestore_repository.dart';

/// Repository for user operations
class UserRepository {
  final FirestoreRepository _firestoreRepo = FirestoreRepository();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  /// Create user profile in Firestore
  Future<void> createUserProfile(UserModel user) async {
    try {
      debugPrint('🔥 Creating user profile in Firestore...');
      debugPrint('📄 User ID: ${user.id}');
      debugPrint('📧 User Email: ${user.email}');
      debugPrint('👤 User Name: ${user.displayName}');
      debugPrint('📊 User Data: ${user.toFirestore()}');
      
      await _firestoreRepo.setDocument(
        collectionName: 'users',
        documentId: user.id,
        data: user.toFirestore(),
      );
      
      debugPrint('✅ User profile created successfully in Firestore!');
    } catch (e) {
      debugPrint('❌ Error creating user profile: $e');
      rethrow;
    }
  }

  /// Check if user exists in Firestore
  Future<bool> userExists(String userId) async {
    try {
      final doc = await _firestoreRepo.getDocumentById(
        collectionName: 'users',
        documentId: userId,
      );
      
      return doc.exists;
    } catch (e) {
      debugPrint('Error checking user existence: $e');
      return false;
    }
  }

  /// Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _firestoreRepo.getDocumentById(
        collectionName: 'users',
        documentId: userId,
      );
      
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    } catch (e) {
      rethrow;
    }
  }

  /// Get current user profile
  Future<UserModel?> getCurrentUserProfile() async {
    final userId = currentUserId;
    if (userId == null) return null;
    return await getUserById(userId);
  }

  /// Update user profile
  Future<void> updateUserProfile(UserModel user) async {
    try {
      await _firestoreRepo.setDocument(
        collectionName: 'users',
        documentId: user.id,
        data: user.toFirestore(),
        merge: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Update user last login time
  Future<void> updateLastLogin() async {
    final userId = currentUserId;
    if (userId == null) return;

    try {
      await _firestoreRepo.setDocument(
        collectionName: 'users',
        documentId: userId,
        data: {
          'lastLoginAt': Timestamp.now(),
        },
        merge: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Add product to wishlist
  Future<void> addToWishlist(String productId) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    try {
      final user = await getUserById(userId);
      if (user == null) {
        throw Exception('User profile not found');
      }

      final updatedWishlist = Set<String>.from(user.wishlist)..add(productId);
      
      await _firestoreRepo.setDocument(
        collectionName: 'users',
        documentId: userId,
        data: {'wishlist': updatedWishlist.toList()},
        merge: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Remove product from wishlist
  Future<void> removeFromWishlist(String productId) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    try {
      final user = await getUserById(userId);
      if (user == null) {
        throw Exception('User profile not found');
      }

      final updatedWishlist = Set<String>.from(user.wishlist)..remove(productId);
      
      await _firestoreRepo.setDocument(
        collectionName: 'users',
        documentId: userId,
        data: {'wishlist': updatedWishlist.toList()},
        merge: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Toggle wishlist item
  Future<bool> toggleWishlist(String productId) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    try {
      final user = await getUserById(userId);
      if (user == null) {
        throw Exception('User profile not found');
      }

      final isInWishlist = user.wishlist.contains(productId);
      
      if (isInWishlist) {
        await removeFromWishlist(productId);
      } else {
        await addToWishlist(productId);
      }
      
      return !isInWishlist;
    } catch (e) {
      rethrow;
    }
  }

  /// Check if product is in wishlist
  Future<bool> isProductInWishlist(String productId) async {
    final userId = currentUserId;
    if (userId == null) return false;

    try {
      final user = await getUserById(userId);
      return user?.wishlist.contains(productId) ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Get wishlist products (returns product IDs)
  Future<List<String>> getWishlist() async {
    final userId = currentUserId;
    if (userId == null) return [];

    try {
      final user = await getUserById(userId);
      return user?.wishlist ?? [];
    } catch (e) {
      return [];
    }
  }

  /// Update user preferences
  Future<void> updatePreferences(Map<String, dynamic> preferences) async {
    final userId = currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    try {
      await _firestoreRepo.setDocument(
        collectionName: 'users',
        documentId: userId,
        data: {'preferences': preferences},
        merge: true,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Stream user profile
  Stream<UserModel?> streamUserProfile(String userId) {
    return _firestoreRepo
        .streamDocument(collectionName: 'users', documentId: userId)
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  /// Stream current user profile
  Stream<UserModel?> streamCurrentUserProfile() {
    final userId = currentUserId;
    if (userId == null) {
      return Stream.value(null);
    }
    return streamUserProfile(userId);
  }

  /// Delete user profile from Firestore only
  Future<void> deleteUserProfile(String userId) async {
    try {
      debugPrint('Deleting user profile from Firestore: $userId');
      await _firestoreRepo.deleteDocument(
        collectionName: 'users',
        documentId: userId,
      );
      debugPrint('User profile deleted successfully from Firestore');
    } catch (e) {
      debugPrint('Error deleting user profile: $e');
      rethrow;
    }
  }

  /// Upload profile image to Cloudinary
  Future<String> uploadProfileImage(String userId, XFile image) async {
    try {
      debugPrint('📤 Uploading profile image for user: $userId');
      
      // Upload to Cloudinary with user-specific folder
      final response = await CloudinaryService.uploadImage(
        imageFile: image,
        folder: '${CloudinaryConstants.profileImageFolder}/$userId',
      );
      
      debugPrint('✅ Profile image uploaded successfully to Cloudinary: ${response.secureUrl}');
      return response.secureUrl;
    } catch (e) {
      debugPrint('❌ Error uploading profile image to Cloudinary: $e');
      rethrow;
    }
  }

  /// Update user image URL in Firestore
  Future<void> updateUserImage(String userId, String imageUrl) async {
    try {
      debugPrint('🔄 Updating user image URL in Firestore for user: $userId');
      
      await _firestoreRepo.setDocument(
        collectionName: 'users',
        documentId: userId,
        data: {'photoURL': imageUrl},
        merge: true,
      );
      
      debugPrint('✅ User image URL updated successfully in Firestore');
    } catch (e) {
      debugPrint('❌ Error updating user image URL: $e');
      rethrow;
    }
  }

  /// Delete user account and profile
  Future<void> deleteUserAccount() async {
    final userId = currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    try {
      // Delete Firestore document
      await _firestoreRepo.deleteDocument(
        collectionName: 'users',
        documentId: userId,
      );
      
      // Delete Firebase Auth user
      await _auth.currentUser?.delete();
    } catch (e) {
      rethrow;
    }
  }
}
