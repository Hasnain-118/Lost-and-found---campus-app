import 'package:flutter/material.dart';

import '../navigation/main_shell.dart';
import '../viewmodels/app_drawer_view_model.dart';
import 'user_profile_avatar.dart';

/// Central navigation drawer shown by [MainShell].
///
/// Destination data and profile identity come from [AppDrawerViewModel];
/// this widget only renders them and forwards navigation.
class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key, required this.currentTab});

  /// Currently selected shell tab: 0 Home, 1 Search, 2 Chats, 3 Profile.
  final int currentTab;

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  late final AppDrawerViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = AppDrawerViewModel(currentTab: widget.currentTab);
  }

  @override
  void didUpdateWidget(covariant AppDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentTab != widget.currentTab) {
      viewModel.updateCurrentTab(widget.currentTab);
    }
  }

  void _selectTab(BuildContext context, int tabIndex) {
    Navigator.of(context).pop();
    MainShell.goToTab(context, tabIndex);
  }

  void _pushRoute(BuildContext context, String routeName) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed(routeName);
  }

  Future<void> _logout(BuildContext context) async {
    Navigator.of(context).pop();
    await viewModel.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  void _handleDestination(
    BuildContext context,
    AppDrawerDestination destination,
  ) {
    if (destination.isLogout) {
      _logout(context);
    } else if (destination.isTab) {
      _selectTab(context, destination.tabIndex!);
    } else if (destination.route != null) {
      _pushRoute(context, destination.route!);
    }
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF5140EB);

    return Drawer(
      key: const ValueKey('app_drawer'),
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: purple,
              borderRadius: const BorderRadius.only(
                bottomRight: Radius.circular(24),
              ),
              child: InkWell(
                key: const ValueKey('drawer_user_profile'),
                onTap: () => _selectTab(context, 3),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 12, 20),
                  child: Row(
                    children: [
                      const UserProfileAvatar(
                        size: 56,
                        borderColor: Colors.white,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: StreamBuilder<Map<String, dynamic>?>(
                          stream: viewModel.profileStream,
                          builder: (context, snapshot) {
                            final data = snapshot.data ?? const <String, dynamic>{};
                            final name = (data['fullName'] ?? 'Campus member').toString().trim();
                            final dept = (data['department'] ?? '').toString().trim();
                            final campusId = (data['campusId'] ?? '').toString().trim();
                            final subtitle = [
                              if (dept.isNotEmpty) dept,
                              if (campusId.isNotEmpty) campusId,
                            ].join(' ? ');
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name.isEmpty ? 'Campus member' : name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  subtitle.isEmpty ? 'Your campus profile' : subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final destination
                        in AppDrawerViewModel.destinations.take(6)) ...[
                      _buildTile(
                        icon: destination.icon,
                        label: destination.label,
                        selected: viewModel.isSelected(destination),
                        onTap: () => _handleDestination(context, destination),
                      ),
                    ],
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 6, 16, 10),
                      child: Divider(
                        color: Color(0xFFE0E4EF),
                        height: 1,
                        thickness: 1,
                      ),
                    ),
                    _buildTile(
                      icon: AppDrawerViewModel.destinations.last.icon,
                      label: AppDrawerViewModel.destinations.last.label,
                      selected: false,
                      isDestructive:
                          AppDrawerViewModel.destinations.last.isDestructive,
                      onTap: () => _handleDestination(
                        context,
                        AppDrawerViewModel.destinations.last,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
              child: Text(
                AppDrawerViewModel.footer,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.blueGrey.shade300,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    const purple = Color(0xFF5140EB);
    const dark = Color(0xFF182237);
    const tint = Color(0xFFEFEDFF);

    final Color foreground = isDestructive
        ? Colors.red
        : (selected ? purple : dark);
    final Color iconColor = isDestructive
        ? Colors.red
        : (selected ? purple : Colors.blueGrey);

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? tint : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: ValueKey('drawer_item_$label'),
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Center(child: Icon(icon, color: iconColor, size: 22)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: foreground,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ),
                if (selected) ...[
                  const SizedBox(width: 12),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: purple,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
