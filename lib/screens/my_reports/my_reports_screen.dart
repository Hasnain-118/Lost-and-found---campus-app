import 'package:flutter/material.dart';

import '../../models/report_item.dart';
import '../../services/reports_repository.dart';
import '../../viewmodels/my_reports_view_model.dart';
import '../../widgets/app_menu_button.dart';
import 'edit_report_screen.dart';

/// View for the My Reports screen.
///
/// All state (repository, live reports, filter selection, counts)
/// comes from [MyReportsViewModel]; this widget only renders.
class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key, this.repository});

  /// Optional repository override, used by tests to run without Firebase.
  final ReportsRepository? repository;

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  late final MyReportsViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = MyReportsViewModel(repository: widget.repository);
    viewModel.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _editReport(ReportItem report) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EditReportScreen(report: report, repository: viewModel.repository),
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
            'This will permanently remove ${report.itemName} from your '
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
      await viewModel.repository.deleteReport(report);
      _showMessage('${report.itemName} was deleted.');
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
          stream: viewModel.reportsStream,
          builder: (context, snapshot) {
            final allReports = snapshot.data ?? const <ReportItem>[];

            final lostCount = viewModel.countLost(allReports);
            final foundCount = viewModel.countFound(allReports);
            final returnedCount = viewModel.countReturned(allReports);

            final reports = viewModel.applyFilter(allReports);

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
                        viewModel.selectedFilter == 0,
                        () => viewModel.setSelectedFilter(0),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        'My Found · $foundCount',
                        viewModel.selectedFilter == 1,
                        () => viewModel.setSelectedFilter(1),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        'Returned · $returnedCount',
                        viewModel.selectedFilter == 2,
                        () => viewModel.setSelectedFilter(2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (snapshot.connectionState == ConnectionState.waiting)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),

                  if (snapshot.hasError)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Live updates unavailable right now. Please check your connection.',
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
            child: SizedBox(
              width: 48,
              height: 48,
              child: _buildReportImage(report),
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

  Widget _buildReportImage(ReportItem report) {
    const purple = Color(0xFF5140EB);
    if (report.hasNetworkImage) {
      return Image.network(
        report.imageUrl,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Image.asset(
            report.imageAsset,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _imageFallback(purple),
          );
        },
      );
    }
    return Image.asset(
      report.imageAsset,
      width: 48,
      height: 48,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _imageFallback(purple),
    );
  }

  Widget _imageFallback(Color purple) {
    return Container(
      width: 48,
      height: 48,
      color: const Color(0xFFEFEDFF),
      child: Icon(
        Icons.inventory_2_outlined,
        color: purple,
        size: 22,
      ),
    );
  }
}
