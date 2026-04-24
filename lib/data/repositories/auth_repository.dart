import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Custom exceptions for better error handling
class AuthException implements Exception {
  final String message;
  final String code;

  AuthException(this.message, this.code);

  @override
  String toString() => 'AuthException: $message (Code: $code)';
}

/// Repository for Firebase Authentication operations
class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get current user stream
  Stream<User?> get userStream => _auth.authStateChanges();
  
  /// Get current user (synchronous)
  User? get currentUser => _auth.currentUser;

  /// Check if user is authenticated
  bool get isAuthenticated => _auth.currentUser != null;

  /// Sign up with email and password
  Future<UserCredential> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await userCredential.user?.updateDisplayName(displayName);
      
      // Send email verification
      await sendEmailVerification();

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw AuthException('An unexpected error occurred: $e', 'unknown');
    }
  }

  /// Login with email and password
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw AuthException('An unexpected error occurred: $e', 'unknown');
    }
  }

  /// Send email verification
  Future<void> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw AuthException('Failed to send verification email: $e', 'unknown');
    }
  }

  /// Logout user
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw AuthException('Failed to sign out: $e', 'unknown');
    }
  }

  /// Sign in with Google
  Future<UserCredential> signInWithGoogle() async {
    try {
      // Initialize Google Sign-In
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email'],
      );

      // Sign out from Google to ensure account picker shows
      await googleSignIn.signOut();

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        throw AuthException('Google Sign-In was cancelled by user', 'cancelled');
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final UserCredential userCredential = await _auth.signInWithCredential(credential);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getErrorMessage(e), e.code);
    } catch (e) {
      if (e.toString().contains('cancelled')) {
        throw AuthException('Google Sign-In was cancelled', 'cancelled');
      }
      throw AuthException('Failed to sign in with Google: $e', 'google_signin_failed');
    }
  }

  /// Delete user account
  Future<void> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.delete();
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw AuthException('Failed to delete account: $e', 'unknown');
    }
  }

  /// Send password reset email for forgot password flow
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      // Trim email input
      final trimmedEmail = email.trim();
      
      // Validate email format
      if (!_isValidEmail(trimmedEmail)) {
        throw AuthException('Please enter a valid email address', 'invalid-email');
      }
      
      await _auth.sendPasswordResetEmail(email: trimmedEmail);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw AuthException('Failed to send reset email: $e', 'unknown');
    }
  }

  /// Reset password (legacy method for compatibility)
  Future<void> resetPassword({required String email}) async {
    await sendPasswordResetEmail(email);
  }

  /// Update user profile
  Future<void> updateProfile({
    String? displayName,
    String? photoURL,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.updateDisplayName(displayName);
        await user.updatePhotoURL(photoURL);
        await user.reload();
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getErrorMessage(e), e.code);
    } catch (e) {
      throw AuthException('Failed to update profile: $e', 'unknown');
    }
  }

  /// Validate email format
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  /// Get user-friendly error message from Firebase Auth exception
  String _getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists for this email.';
      case 'user-not-found':
        return 'No user found for this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Try again later.';
      case 'operation-not-allowed':
        return 'Operation not allowed. Please contact support.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return e.message ?? 'An authentication error occurred.';
    }
  }
}
