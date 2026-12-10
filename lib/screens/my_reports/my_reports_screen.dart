import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../models/report_item.dart';
import '../../services/reports_repository.dart';
import '../../widgets/app_menu_button.dart';
import 'edit_report_screen.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key, this.repository});

  /// Optional repository override, used by tests to run without Firebase.
  final ReportsRepository? repository;

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  static final List<ReportItem> _sampleReports = [
    ReportItem.sample(
      id: 'sample-1',
      title: 'Navy Herschel backpack',
      subtitle: 'Library Desk · Today, 2:35 PM',
      type: 'Lost',
      status: 'Searching',
      image: 'assets/images/bag.png',
    ),
    ReportItem.sample(
      id: 'sample-2',
      title: 'University ID card',
      subtitle: 'Security Office · 6 Oct',
      type: 'Lost',
      status: 'Returned',
      image: 'assets/images/wallet.png',
    ),
    ReportItem.sample(
      id: 'sample-3',
      title: 'Sage insulated bottle',
      subtitle: 'Sports Complex · 2 Oct',
      type: 'Found',
      status: 'Returned',
      image: 'assets/images/bottle.png',
    ),
    ReportItem.sample(
      id: 'sample-4',
      title: 'Silver laptop',
      subtitle: 'Cafeteria · 28 Sep',
      type: 'Found',
      status: 'Handover planned',
      image: 'assets/images/phone.png',
    ),
    ReportItem.sample(
      id: 'sample-5',
      title: 'Keys with teal keyring',
      subtitle: 'Block A entrance · 21 Sep',
      type: 'Found',
      status: 'Reported',
      image: 'assets/images/bag.png',
    ),
    ReportItem.sample(
      id: 'sample-6',
      title: 'Black umbrella',
      subtitle: 'Bus stop shelter · 12 Sep',
      type: 'Found',
      status: 'Returned',
      image: 'assets/images/backpack.png',
    ),
    ReportItem.sample(
      id: 'sample-7',
      title: 'Leather wallet',
      subtitle: 'Block A · 30 Aug',
      type: 'Lost',
      status: 'Returned',
      image: 'assets/images/wallet.png',
    ),
    ReportItem.sample(
      id: 'sample-8',
      title: 'Wireless earbuds',
      subtitle: 'Gym locker room · 18 Aug',
      type: 'Lost',
      status: 'Returned',
      image: 'assets/images/phone.png',
    ),
    ReportItem.sample(
      id: 'sample-9',
      title: 'Calculator',
      subtitle: 'Exam hall · 2 Aug',
      type: 'Found',
      status: 'Returned',
      image: 'assets/images/bottle.png',
    ),
  ];

  late final ReportsRepository _repository;
  late final Stream<List<ReportItem>> _reportsStream;
  int _selectedFilter = 0;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? FirestoreReportsRepository();
    _reportsStream = _repository.watchReports();
  }

  bool get _signedIn {
    if (Firebase.apps.isEmpty) return false;
    try {
      return FirebaseAuth.instance.currentUser != null;
    } catch (_) {
      return false;
    }
  }

  List<ReportItem> _applyFilter(List<ReportItem> allReports) {
    switch (_selectedFilter) {
      case 0:
        return allReports.where((report) => report.isLost).toList();
      case 1:
        return allReports.where((report) => !report.isLost).toList();
      default:
        return allReports.where((report) => report.isReturned).toList();
    }
  }

  Future<void> _editReport(ReportItem report) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EditReportScreen(report: report, repository: _repository),
      ),
    );

    if (updated == true) {
      _showMessage('Report updated.');
    }
  }

  Future<void> _deleteReport(ReportItem report) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete report?'),
          content: Text(
            'This will permanently remove “${report.itemName}” from your '
            'reports. This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              key: const ValueKey('confirm_delete_report'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFDC2626),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await _repository.deleteReport(report);
      _showMessage('“${report.itemName}” was deleted.');
    } catch (_) {
      _showMessage('Could not delete the report. Please try again.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFFF8F9FD);

    return Scaffold(
      key: const ValueKey('my_reports_screen'),
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF182237)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My reports',
          style: TextStyle(
            color: Color(0xFF182237),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: const [AppMenuButton()],
      ),
      body: SafeArea(
        child: StreamBuilder<List<ReportItem>>(
          stream: _reportsStream,
          builder: (context, snapshot) {
            final liveReports = snapshot.data ?? const <ReportItem>[];
            // Show the built-in examples only in a preview environment (no
            // signed-in Firebase user). Real users see their own reports, or
            // the empty state below.
            final combinedReports = liveReports.isEmpty && !_signedIn
                ? _sampleReports
                : liveReports;

            final lostCount = combinedReports
                .where((report) => report.isLost)
                .length;
            final foundCount = combinedReports
                .where((report) => !report.isLost)
                .length;
            final returnedCount = combinedReports
                .where((report) => report.isReturned)
                .length;

            final reports = _applyFilter(combinedReports);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Everything you\'ve reported on campus',
                    style: TextStyle(fontSize: 13, color: Colors.blueGrey),
                  ),
                  const SizedBox(height: 16),

                  // Filter Chips
                  Row(
                    children: [
                      _buildFilterChip(
                        'My Lost · $lostCount',
                        _selectedFilter == 0,
                        () => setState(() => _selectedFilter = 0),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        'My Found · $foundCount',
                        _selectedFilter == 1,
                        () => setState(() => _selectedFilter = 1),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        'Returned · $returnedCount',
                        _selectedFilter == 2,
                        () => setState(() => _selectedFilter = 2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (snapshot.hasError)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Live updates unavailable right now; showing saved list.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange.shade800,
                        ),
                      ),
                    ),

                  // Report Cards
                  if (reports.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE0E4EF)),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            color: Colors.blueGrey,
                            size: 36,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Nothing here yet',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.blueGrey,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...reports.map(_buildReportCard),

                  const SizedBox(height: 8),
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
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    const purple = Color(0xFF5140EB);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFEDFF) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFEFEDFF)
                : const Color(0xFFE0E4EF),
          ),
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

  Widget _buildReportCard(ReportItem report) {
    const purple = Color(0xFF5140EB);
    final isReturned = report.isReturned;
    final canManage = !report.isSample;

    return Container(
      key: ValueKey('my_report_${report.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E4EF)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              report.imageAsset,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 48,
                  height: 48,
                  color: const Color(0xFFEFEDFF),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: purple,
                    size: 22,
                  ),
                );
              },
            ),
          ),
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
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: report.isLost
                            ? const Color(0xFFEFEDFF)
                            : const Color(0xFFE8F8F0),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        report.displayType,
                        style: TextStyle(
                          fontSize: 10,
                          color: report.isLost
                              ? purple
                              : const Color(0xFF059669),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isReturned
                            ? const Color(0xFFE8F8F0)
                            : const Color(0xFFEFEDFF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        report.displayStatus,
                        style: TextStyle(
                          fontSize: 10,
                          color: isReturned ? const Color(0xFF059669) : purple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (canManage)
            PopupMenuButton<String>(
              key: ValueKey('report_menu_${report.id}'),
              tooltip: 'Manage report',
              icon: const Icon(
                Icons.more_vert,
                size: 20,
                color: Colors.blueGrey,
              ),
              onSelected: (value) {
                if (value == 'edit') {
                  _editReport(report);
                } else if (value == 'delete') {
                  _deleteReport(report);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 18),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: Color(0xFFDC2626),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Delete',
                        style: TextStyle(color: Color(0xFFDC2626)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
