import 'package:flutter_test/flutter_test.dart';
import 'package:test2/services/auth_repository.dart';
import 'package:test2/viewmodels/verify_email_view_model.dart';

class _AuthRepositoryStub implements AuthRepository {
  bool emailVerified = false;
  int verificationEmailsSent = 0;

  @override
  Future<bool> checkEmailVerified() async => emailVerified;

  @override
  Future<void> sendEmailVerification() async {
    verificationEmailsSent++;
  }

  @override
  String friendlyError(Object error) => 'Unexpected error';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'verification continues only after Firebase confirms the email',
    () async {
      final repository = _AuthRepositoryStub()..emailVerified = true;
      var verified = false;
      final viewModel = VerifyEmailViewModel(
        authRepository: repository,
        onVerified: () => verified = true,
      );

      await viewModel.checkVerification();

      expect(verified, isTrue);
      viewModel.dispose();
    },
  );

  test(
    'unverified email shows guidance and can resend the verification link',
    () async {
      final repository = _AuthRepositoryStub();
      String? message;
      final viewModel = VerifyEmailViewModel(
        authRepository: repository,
        onMessage: (value) => message = value,
      );

      await viewModel.checkVerification();
      expect(message, contains('Email not verified'));

      await viewModel.resendVerificationEmail();
      expect(repository.verificationEmailsSent, 1);
      expect(message, contains('Verification email sent'));
      viewModel.dispose();
    },
  );
}
