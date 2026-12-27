import 'package:flutter/foundation.dart';

/// Holds the selected tab and lazily-built tab flags for [MainShell].
class MainShellViewModel extends ChangeNotifier {
  MainShellViewModel({int initialTab = 0}) : _currentTab = initialTab;

  int _currentTab;
  int get currentTab => _currentTab;

  final List<bool> built = [true, false, false, false];

  /// Maps shell tabs (0–3) to the five bottom bar slots
  /// (0 Home, 1 Search, 2 Report, 3 Chats, 4 Profile).
  static int slotForTab(int tabIndex) {
    switch (tabIndex) {
      case 1:
        return 1;
      case 2:
        return 3;
      case 3:
        return 4;
      default:
        return 0;
    }
  }

  void selectTab(int tabIndex) {
    if (tabIndex < 0 || tabIndex > 3 || tabIndex == _currentTab) return;
    _currentTab = tabIndex;
    built[tabIndex] = true;
    notifyListeners();
  }
}
