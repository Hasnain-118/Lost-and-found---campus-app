import 'package:flutter/material.dart';

/// ViewModel for the verify email screen.
///
/// Owns the form key and verification actions; snackbars are
/// delegated to a callback.
class VerifyEmailViewModel extends ChangeNotifier {
  VerifyEmailViewModel({this.onMessage});

  final void Function(String text)? onMessage;

  final formKey = GlobalKey<FormState>();

  bool verify() {
    if (!formKey.currentState!.validate()) return false;
    onMessage?.call('Code entered. Verification is not connected yet.');
    return true;
  }

  void resendCode() {
    onMessage?.call('Resending is not connected yet.');
  }
}
