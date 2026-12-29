import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

/// Data access contract for authentication and the current campus profile.
abstract class AuthRepository {
  bool get isSignedIn;
  String? get currentUserId;
  String? get currentUserEmail;
  String get greetingName;

  Stream<Map<String, dynamic>?> watchCurrentUserProfile();

  Future<void> updateProfileImage(String imageUrl);

  // Email verification
  Future<void> sendEmailVerification();
  Future<bool> checkEmailVerified();

  // Authentication
  Future<void> signIn({
    required String email,
    required String password,
  });

  Future<void> signInWithGoogle();

  Future<void> signUp({
    required String fullName,
    required String email,
    required String campusId,
    required String phone,
    required String? department,
    required String password,
  });

  Future<void> sendPasswordReset({required String email});
  Future<void> signOut();

  String friendlyError(Object error);
}

/// Firebase-backed implementation.
class FirebaseAuthRepository implements AuthRepository {
  static final Future<void> _googleSignInInitialization = GoogleSignIn.instance
      .initialize();

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  FirebaseAuth? get _auth {
    if (!_firebaseReady) return null;

    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  @override
  bool get isSignedIn => _auth?.currentUser != null;

  @override
  String? get currentUserId => _auth?.currentUser?.uid;

  @override
  String? get currentUserEmail => _auth?.currentUser?.email;

  @override
  String get greetingName {
    final user = _auth?.currentUser;
    final displayName = user?.displayName?.trim() ?? '';

    if (displayName.isNotEmpty) {
      return displayName.split(' ').first;
    }

    final email = user?.email?.trim() ?? '';

    if (email.contains('@')) {
      return email.split('@').first;
    }

    return 'there';
  }

  @override
  Stream<Map<String, dynamic>?> watchCurrentUserProfile() {
    if (!_firebaseReady) {
      return Stream<Map<String, dynamic>?>.value(null);
    }

    final uid = currentUserId;

    if (uid == null) {
      return Stream<Map<String, dynamic>?>.value(null);
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) {
      final data = doc.data();

      if (data == null) return null;

      return Map<String, dynamic>.from(data);
    });
  }

  @override
  Future<void> updateProfileImage(String imageUrl) async {
    if (!_firebaseReady) return;

    final uid = currentUserId;

    if (uid == null) {
      throw StateError('No signed-in user.');
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .set({
      'profileImageUrl': imageUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ==========================================
  // SIGN IN
  // ==========================================

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final auth = _auth;

    if (auth == null) {
      throw StateError(
        'Firebase Authentication is not initialized.',
      );
    }

    final credential = await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    // Prevent unverified users from logging in.
    if (user != null && !user.emailVerified) {
      await auth.signOut();

      throw FirebaseAuthException(
        code: 'email-not-verified',
        message: 'Please verify your email before logging in.',
      );
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    final auth = _auth;

    if (auth == null) {
      throw StateError(
        'Firebase Authentication is not initialized.',
      );
    }

    late final UserCredential userCredential;
    if (kIsWeb) {
      userCredential = await auth.signInWithPopup(GoogleAuthProvider());
    } else {
      await _googleSignInInitialization;
      final googleUser = await GoogleSignIn.instance.authenticate();
      final idToken = googleUser.authentication.idToken;

      if (idToken == null) {
        throw StateError(
          'Google sign-in is not fully configured. Enable Google in Firebase '
          'Authentication and update google-services.json with the web OAuth '
          'client and your Android signing certificate fingerprints.',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      userCredential = await auth.signInWithCredential(credential);
    }

    final user = userCredential.user;

    if (user == null) {
      throw StateError('Google sign-in failed.');
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
      'uid': user.uid,
      'fullName': user.displayName ?? '',
      'email': user.email ?? '',
      'profileImageUrl': user.photoURL ?? '',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ==========================================
  // SIGN UP
  // ==========================================

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String campusId,
    required String phone,
    required String? department,
    required String password,
  }) async {
    final auth = _auth;

    if (auth == null) {
      throw StateError(
        'Firebase Authentication is not initialized.',
      );
    }

    final cleanEmail = email.trim();

    final credential = await auth.createUserWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw StateError('Account creation failed.');
    }

    await user.updateDisplayName(fullName);

    // Save user profile in Firestore.
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
      'uid': user.uid,
      'fullName': fullName,
      'email': cleanEmail,
      'campusId': campusId,
      'department': department ?? '',
      'phone': phone,
      'profileImageUrl': '',
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Send Firebase email verification link.
    await user.sendEmailVerification();
  }

  // ==========================================
  // EMAIL VERIFICATION
  // ==========================================

  @override
  Future<void> sendEmailVerification() async {
    final user = _auth?.currentUser;

    if (user == null) {
      throw StateError('No signed-in user.');
    }

    await user.sendEmailVerification();
  }

  @override
  Future<bool> checkEmailVerified() async {
    final auth = _auth;
    final user = auth?.currentUser;

    if (auth == null || user == null) {
      throw StateError('No signed-in user.');
    }

    // Refresh Firebase user information.
    await user.reload();

    final refreshedUser = auth.currentUser;

    return refreshedUser?.emailVerified ?? false;
  }

  // ==========================================
  // FORGOT PASSWORD
  // ==========================================

  @override
  Future<void> sendPasswordReset({
    required String email,
  }) async {
    final auth = _auth;

    if (auth == null) {
      throw StateError('Firebase is not initialized.');
    }

    await auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  // ==========================================
  // SIGN OUT
  // ==========================================

  @override
  Future<void> signOut() async {
    final auth = _auth;

    if (auth == null) return;

    await auth.signOut();
  }

  // ==========================================
  // ERROR HANDLING
  // ==========================================

  @override
  String friendlyError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'operation-not-allowed':
          return 'This sign-in method is disabled in Firebase Authentication.';

        case 'invalid-email':
          return 'Invalid email address format.';

        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';

        case 'user-disabled':
          return 'This account has been disabled.';

        case 'email-already-in-use':
          return 'This email is already registered. Try logging in.';

        case 'weak-password':
          return 'Password is too weak. Use at least 8 characters.';

        case 'email-not-verified':
          return 'Please verify your email before logging in.';

        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';

        case 'popup-closed-by-user':
        case 'cancelled-popup-request':
        case 'web-context-cancelled':
          return 'Google sign-in was cancelled.';

        case 'account-exists-with-different-credential':
          return 'An account already exists with this email using another sign-in method.';

        case 'network-request-failed':
          return 'Network error. Please check your internet connection.';

        default:
          return error.message ??
              'Authentication failed. Please try again.';
      }
    }

    if (error is GoogleSignInException) {
      switch (error.code) {
        case GoogleSignInExceptionCode.canceled:
          return 'Google sign-in was cancelled.';
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
          return 'Google sign-in is not configured. Enable Google in Firebase '
              'Authentication, add the Android signing certificate fingerprints, '
              'and download the updated google-services.json.';
        default:
          return error.description ?? 'Google sign-in failed.';
      }
    }

    if (error is StateError) {
      return error.message.toString();
    }

    if (error is FirebaseException) {
      return error.message ?? 'Firebase request failed (${error.code}).';
    }

    return 'Something went wrong. Please try again.';
  }
}
