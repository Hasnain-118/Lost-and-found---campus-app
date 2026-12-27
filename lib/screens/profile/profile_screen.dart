import 'package:flutter/material.dart';

import '../../models/report_item.dart';
import '../../viewmodels/profile_view_model.dart';
import '../../widgets/app_menu_button.dart';
import '../../widgets/user_profile_avatar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = ProfileViewModel();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _changePhoto() async {
    try {
      final url = await viewModel.pickAndUploadProfileImage();
      if (!mounted) return;
      if (url != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('Profile picture updated.')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Could not update profile picture: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF5140EB);
    const background = Color(0xFFF8F9FD);

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            backgroundColor: background,
            elevation: 0,
            leading: const AppMenuButton(),
            title: const Text(
              'My campus profile',
              style: TextStyle(
                color: Color(0xFF182237),
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: Color(0xFF182237)),
                onPressed: () {
                  Navigator.pushNamed(context, '/settings');
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(
            child: StreamBuilder<Map<String, dynamic>?>(
              stream: viewModel.profileStream,
              builder: (context, profileSnapshot) {
                final profile = profileSnapshot.data ?? const <String, dynamic>{};
                final fullName = (profile['fullName'] ?? viewModel.greetingName).toString().trim();
                final email = (profile['email'] ?? viewModel.email ?? '').toString().trim();
                final department = (profile['department'] ?? '').toString().trim();
                final campusId = (profile['campusId'] ?? '').toString().trim();
                final subtitle = [
                  if (department.isNotEmpty) department,
                  if (campusId.isNotEmpty) campusId,
                ].join(' · ');

                return StreamBuilder<List<ReportItem>>(
                  stream: viewModel.reportsStream,
                  builder: (context, reportsSnapshot) {
                    final allReports = reportsSnapshot.data ?? const <ReportItem>[];
                    final lostCount = viewModel.countLost(allReports);
                    final foundCount = viewModel.countFound(allReports);
                    final returnedCount = viewModel.countReturned(allReports);
                    final visibleReports = viewModel.filteredReports(allReports);

                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Stack(
                                children: [
                                  UserProfileAvatar(
                                    size: 64,
                                    borderColor: const Color(0xFFE0E4EF),
                                    showEditBadge: true,
                                    onTap: _changePhoto,
                                  ),
                                  if (viewModel.isUploadingPhoto)
                                    Positioned.fill(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.35),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Center(
                                          child: SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      fullName.isEmpty ? 'Campus member' : fullName,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF182237),
                                      ),
                                    ),
                                    if (email.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        email,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.blueGrey,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 2),
                                    Text(
                                      subtitle.isEmpty ? 'Complete your profile from signup details' : subtitle,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.blueGrey,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFEDFF),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'Campus member',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: purple,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: viewModel.isUploadingPhoto ? null : _changePhoto,
                              icon: const Icon(Icons.photo_camera_outlined, size: 18),
                              label: Text(viewModel.isUploadingPhoto ? 'Uploading photo...' : 'Change profile picture'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFFE0E4EF)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStatItem('$returnedCount', 'Returned'),
                                _buildStatItem('${allReports.length}', 'Reports'),
                                _buildStatItem('${lostCount + foundCount}', 'Active'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'My reports',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF182237),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _buildTabChip('Lost · $lostCount', viewModel.selectedFilterIndex == 0, () => viewModel.selectFilter(0)),
                              const SizedBox(width: 8),
                              _buildTabChip('Found · $foundCount', viewModel.selectedFilterIndex == 1, () => viewModel.selectFilter(1)),
                              const SizedBox(width: 8),
                              _buildTabChip('Returned · $returnedCount', viewModel.selectedFilterIndex == 2, () => viewModel.selectFilter(2)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (reportsSnapshot.connectionState == ConnectionState.waiting)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (visibleReports.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFFE0E4EF)),
                              ),
                              child: const Text(
                                'No reports in this section yet.',
                                style: TextStyle(color: Colors.blueGrey),
                              ),
                            )
                          else
                            for (final report in visibleReports.take(10))
                              _buildReportItemCard(report),
                          const SizedBox(height: 16),
                          const Center(
                            child: Text(
                              'A little care, a closer campus. Thanks for being part of it.',
                              style: TextStyle(fontSize: 11, color: Colors.blueGrey),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String val, String label, {Color? color}) {
    return Column(
      children: [
        Text(
          val,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color ?? const Color(0xFF182237),
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
      ],
    );
  }

  Widget _buildTabChip(String label, bool isSelected, VoidCallback onTap) {
    const purple = Color(0xFF5140EB);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFEDFF) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? purple : Colors.blueGrey,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildReportItemCard(ReportItem report) {
    final image = report.hasNetworkImage
        ? Image.network(
            report.imageUrl,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Image.asset(
              report.imageAsset,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
            ),
          )
        : Image.asset(report.imageAsset, width: 48, height: 48, fit: BoxFit.cover);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E4EF)),
      ),
      child: Row(
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(10), child: image),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.itemName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF182237),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  report.subtitle,
                  style: const TextStyle(fontSize: 11, color: Colors.blueGrey),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F8F0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    report.displayStatus,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF059669),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
