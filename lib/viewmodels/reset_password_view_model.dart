import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_repository.dart';

/// ViewModel for the reset password screen.
///
/// Owns the email controller, the link-sent flag and the loading flag,
/// and delegates password reset to [AuthRepository]. Snackbars are
/// delegated to a callback.
class ResetPasswordViewModel extends ChangeNotifier {
  ResetPasswordViewModel({
    AuthRepository? authRepository,
    this.onMessage,
  }) : _authRepository = authRepository ?? FirebaseAuthRepository();

  final AuthRepository _authRepository;
  final void Function(String message)? onMessage;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();

  bool isLinkSent = false;
  bool isLoading = false;

  String friendlyResetError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'Invalid email address format.';
        case 'user-not-found':
          return 'No account found with this email address.';
        case 'too-many-requests':
          return 'Too many requests. Please try again later.';
        case 'network-request-failed':
          return 'Network error. Please check your internet connection.';
      }
    }
    return _authRepository.friendlyError(e);
  }

  Future<void> sendResetLink() async {
    if (isLoading || !formKey.currentState!.validate()) return;

    isLoading = true;
    isLinkSent = false;
    notifyListeners();

    try {
      await _authRepository.sendPasswordReset(
        email: emailController.text.trim(),
      );
      isLinkSent = true;
      notifyListeners();
    } catch (e) {
      onMessage?.call(friendlyResetError(e));
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }
}
