import 'package:flutter/foundation.dart';

import '../services/auth_repository.dart';

/// Coordinates email verification and delegates feedback/navigation to callbacks.
class VerifyEmailViewModel extends ChangeNotifier {
  VerifyEmailViewModel({
    AuthRepository? authRepository,
    this.onMessage,
    this.onVerified,
  }) : _authRepository = authRepository ?? FirebaseAuthRepository();

  final AuthRepository _authRepository;
  final void Function(String text)? onMessage;
  final void Function()? onVerified;

  bool isLoading = false;

  Future<void> resendVerificationEmail() async {
    if (isLoading) return;

    isLoading = true;
    notifyListeners();
    try {
      await _authRepository.sendEmailVerification();
      onMessage?.call(
        'Verification email sent. Check your inbox and spam folder.',
      );
    } catch (error) {
      onMessage?.call(_authRepository.friendlyError(error));
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> checkVerification() async {
    if (isLoading) return;

    isLoading = true;
    notifyListeners();
    try {
      if (await _authRepository.checkEmailVerified()) {
        onVerified?.call();
      } else {
        onMessage?.call(
          'Email not verified yet. Open the link in your inbox first.',
        );
      }
    } catch (error) {
      onMessage?.call(_authRepository.friendlyError(error));
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
