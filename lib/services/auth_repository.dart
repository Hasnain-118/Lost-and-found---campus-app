import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Data access contract for authentication and the current campus profile.
abstract class AuthRepository {
  bool get isSignedIn;
  String? get currentUserId;
  String? get currentUserEmail;
  String get greetingName;

  Stream<Map<String, dynamic>?> watchCurrentUserProfile();

  Future<void> updateProfileImage(String imageUrl);

  Future<void> signIn({
    required String email,
    required String password,
  });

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
///
/// When Firebase has not been initialised (for example in widget tests), the
/// repository falls back to a safe no-op mode so the UI remains navigable,
/// matching [FirestoreReportsRepository].
class FirebaseAuthRepository implements AuthRepository {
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
    return FirebaseFirestore.instance.collection('users').doc(uid).snapshots().map(
      (doc) {
        final data = doc.data();
        if (data == null) return null;
        return Map<String, dynamic>.from(data);
      },
    );
  }

  @override
  Future<void> updateProfileImage(String imageUrl) async {
    if (!_firebaseReady) return;
    final uid = currentUserId;
    if (uid == null) {
      throw StateError('No signed-in user.');
    }
    await FirebaseFirestore.instance.collection('users').doc(uid).set(
      {
        'profileImageUrl': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) return;
    await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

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
    if (auth == null) return;

    final credential = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) return;

    await user.updateDisplayName(fullName);
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'fullName': fullName,
      'email': email,
      'campusId': campusId,
      'department': department ?? '',
      'phone': phone,
      'profileImageUrl': '',
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    final auth = _auth;
    if (auth == null) return;
    await auth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> signOut() async {
    final auth = _auth;
    if (auth == null) return;
    await auth.signOut();
  }

  @override
  String friendlyError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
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
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        case 'network-request-failed':
          return 'Network error. Please check your internet connection.';
        default:
          return error.message ?? 'Authentication failed. Please try again.';
      }
    }
    return 'Something went wrong. Please try again.';
  }
}
