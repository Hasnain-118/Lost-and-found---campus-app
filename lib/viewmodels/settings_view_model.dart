import 'package:flutter/material.dart';

import '../services/auth_repository.dart';

/// ViewModel for the Settings screen.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({AuthRepository? authRepository})
      : _authRepository = authRepository ?? FirebaseAuthRepository();

  final AuthRepository _authRepository;

  static const List<(IconData, String)> options = [
    (Icons.person_outline, 'Profile'),
    (Icons.notifications_none, 'Notifications'),
    (Icons.lock_outline, 'Privacy'),
  ];

  Stream<Map<String, dynamic>?> get profileStream => _authRepository.watchCurrentUserProfile();
  String? get email => _authRepository.currentUserEmail;

  Future<void> logout() async {
    await _authRepository.signOut();
  }
}
