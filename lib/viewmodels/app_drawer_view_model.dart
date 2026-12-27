import 'package:flutter/material.dart';

import '../services/auth_repository.dart';

/// A destination row in [AppDrawer].
class AppDrawerDestination {
  const AppDrawerDestination({
    required this.label,
    required this.icon,
    required this.tabIndex,
    this.route,
    this.isDestructive = false,
  });

  final String label;
  final IconData icon;

  /// Shell tab index, or `null` for a pushed route / logout.
  final int? tabIndex;
  final String? route;
  final bool isDestructive;

  bool get isTab => tabIndex != null;
  bool get isLogout => route == '/login';
}

/// ViewModel for the central navigation drawer.
class AppDrawerViewModel extends ChangeNotifier {
  AppDrawerViewModel({required this.currentTab, AuthRepository? authRepository})
      : _authRepository = authRepository ?? FirebaseAuthRepository();

  final AuthRepository _authRepository;
  int currentTab;

  static const String footer = 'Lost & Found · Campus';

  static const List<AppDrawerDestination> destinations = [
    AppDrawerDestination(
      label: 'Home',
      icon: Icons.home_rounded,
      tabIndex: 0,
    ),
    AppDrawerDestination(
      label: 'Search',
      icon: Icons.search_rounded,
      tabIndex: 1,
    ),
    AppDrawerDestination(
      label: 'Report Lost/Found',
      icon: Icons.add_circle_outline_rounded,
      tabIndex: null,
      route: '/report-selection',
    ),
    AppDrawerDestination(
      label: 'Chats',
      icon: Icons.chat_bubble_outline_rounded,
      tabIndex: 2,
    ),
    AppDrawerDestination(
      label: 'My Reports',
      icon: Icons.receipt_long_rounded,
      tabIndex: null,
      route: '/my-reports',
    ),
    AppDrawerDestination(
      label: 'Settings',
      icon: Icons.settings_outlined,
      tabIndex: null,
      route: '/settings',
    ),
    AppDrawerDestination(
      label: 'Logout',
      icon: Icons.logout_rounded,
      tabIndex: null,
      route: '/login',
      isDestructive: true,
    ),
  ];

  Stream<Map<String, dynamic>?> get profileStream => _authRepository.watchCurrentUserProfile();

  Future<void> signOut() => _authRepository.signOut();

  bool isSelected(AppDrawerDestination destination) =>
      destination.tabIndex != null && destination.tabIndex == currentTab;

  void updateCurrentTab(int tab) {
    currentTab = tab;
    notifyListeners();
  }
}
