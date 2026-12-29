import 'package:flutter/material.dart';

import '../services/auth_repository.dart';

/// ViewModel for the login screen.
///
/// Owns the form state (email/password controllers, visibility toggle,
/// loading flag) and delegates sign-in to [AuthRepository]. Navigation and
/// snackbars are delegated to callbacks so the View stays UI-only.
class LoginViewModel extends ChangeNotifier {
  LoginViewModel({
    AuthRepository? authRepository,
    this.onSuccess,
    this.onMessage,
  }) : _authRepository = authRepository ?? FirebaseAuthRepository();

  final AuthRepository _authRepository;
  final void Function()? onSuccess;
  final void Function(String message)? onMessage;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool hidePassword = true;
  bool isLoading = false;

  void toggleHidePassword() {
    hidePassword = !hidePassword;
    notifyListeners();
  }

  String friendlyAuthError(Object e) => _authRepository.friendlyError(e);

  Future<bool> login() async {
    if (isLoading || !formKey.currentState!.validate()) return false;

    isLoading = true;
    notifyListeners();

    try {
      await _authRepository.signIn(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      onSuccess?.call();
      return true;
    } catch (e) {
      onMessage?.call(friendlyAuthError(e));
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> loginWithGoogle() async {
    if (isLoading) return false;

    isLoading = true;
    notifyListeners();

    try {
      await _authRepository.signInWithGoogle();
      onSuccess?.call();
      return true;
    } catch (e) {
      onMessage?.call(friendlyAuthError(e));
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
