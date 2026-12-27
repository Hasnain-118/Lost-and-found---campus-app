import 'package:flutter/material.dart';

import '../screens/browse/search_screen.dart';
import '../screens/chat/chats_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../viewmodels/main_shell_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/custom_bottom_nav.dart';

/// Central, reusable layout for the authenticated part of the app.
///
/// Navigation state lives in [MainShellViewModel]; this widget owns tab
/// callbacks, the drawer key and the lazily-built [IndexedStack] of tabs.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  /// Switches the shell to a main tab.
  ///
  /// [tabIndex]: 0 Home, 1 Search, 2 Chats, 3 Profile.
  static void goToTab(BuildContext context, int tabIndex) {
    final shell = _MainShellState._instance;
    if (shell == null || !shell.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
    shell.selectTab(tabIndex);
  }

  /// Opens the central navigation drawer from any authenticated screen.
  static void openDrawerFrom(BuildContext context) {
    final shell = _MainShellState._instance;
    if (shell == null || !shell.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    shell.openDrawer();
  }

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static _MainShellState? _instance;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final MainShellViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = MainShellViewModel();
    _instance = this;
  }

  @override
  void dispose() {
    if (_instance == this) _instance = null;
    super.dispose();
  }

  void selectTab(int tabIndex) {
    if (!mounted) return;
    viewModel.selectTab(tabIndex);
  }

  void openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFFF8F9FD);

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final currentTab = viewModel.currentTab;
        final built = viewModel.built;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: background,
          drawer: AppDrawer(currentTab: currentTab),
          body: IndexedStack(
            index: currentTab,
            children: [
              if (built[0]) const HomeScreen() else const SizedBox.shrink(),
              if (built[1]) const SearchScreen() else const SizedBox.shrink(),
              if (built[2]) const ChatsScreen() else const SizedBox.shrink(),
              if (built[3]) const ProfileScreen() else const SizedBox.shrink(),
            ],
          ),
          bottomNavigationBar: CustomBottomNav(
            currentIndex: MainShellViewModel.slotForTab(currentTab),
          ),
        );
      },
    );
  }
}
