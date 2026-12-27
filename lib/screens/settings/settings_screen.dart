import 'package:flutter/material.dart';

import '../../viewmodels/settings_view_model.dart';
import '../../widgets/app_menu_button.dart';
import '../../widgets/user_profile_avatar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = SettingsViewModel();
  }

  Future<void> _logout() async {
    await viewModel.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFFF8F9FD);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF182237)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Color(0xFF182237),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: const [AppMenuButton()],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              StreamBuilder<Map<String, dynamic>?>(
                stream: viewModel.profileStream,
                builder: (context, snapshot) {
                  final data = snapshot.data ?? const <String, dynamic>{};
                  final name = (data['fullName'] ?? 'Campus member').toString().trim();
                  final email = (data['email'] ?? viewModel.email ?? '').toString().trim();
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE0E4EF)),
                    ),
                    child: Row(
                      children: [
                        const UserProfileAvatar(size: 52, borderColor: Color(0xFFE0E4EF)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name.isEmpty ? 'Campus member' : name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF182237))),
                              const SizedBox(height: 2),
                              Text(email.isEmpty ? 'No email available' : email,
                                  style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE0E4EF)),
                ),
                child: Column(
                  children: [
                    for (final option in SettingsViewModel.options)
                      ListTile(
                        leading: Icon(option.$1),
                        title: Text(option.$2),
                        subtitle: option.$2 == 'Profile'
                            ? const Text('Profile photo and details are managed from your profile screen.')
                            : null,
                        onTap: option.$2 == 'Profile'
                            ? () => Navigator.pushNamed(context, '/home')
                            : null,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Material(
                color: const Color(0xFFFFF2F2),
                borderRadius: BorderRadius.circular(16),
                child: ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text(
                    'Log out',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                  onTap: _logout,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
