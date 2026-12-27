import 'package:flutter/material.dart';

/// One slot in the shared bottom navigation bar.
class BottomNavItem {
  const BottomNavItem({
    required this.label,
    required this.icon,
    required this.slot,
    this.tabIndex,
    this.isReportAction = false,
  });

  final String label;
  final IconData icon;
  final int slot;

  /// Shell tab index for tab slots; `null` for the central Report action.
  final int? tabIndex;
  final bool isReportAction;
}

/// ViewModel for [CustomBottomNav].
class CustomBottomNavViewModel extends ChangeNotifier {
  CustomBottomNavViewModel({this.currentIndex});

  int? currentIndex;

  static const double iconBandHeight = 48;

  static const List<BottomNavItem> items = [
    BottomNavItem(
      label: 'Home',
      icon: Icons.home_rounded,
      slot: 0,
      tabIndex: 0,
    ),
    BottomNavItem(
      label: 'Search',
      icon: Icons.search_rounded,
      slot: 1,
      tabIndex: 1,
    ),
    BottomNavItem(
      label: 'Report',
      icon: Icons.add,
      slot: 2,
      isReportAction: true,
    ),
    BottomNavItem(
      label: 'Chats',
      icon: Icons.chat_bubble_outline_rounded,
      slot: 3,
      tabIndex: 2,
    ),
    BottomNavItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      slot: 4,
      tabIndex: 3,
    ),
  ];

  bool isSelected(BottomNavItem item) => currentIndex == item.slot;

  void updateCurrentIndex(int? index) {
    currentIndex = index;
    notifyListeners();
  }
}
