import 'package:flutter/material.dart';

import '../../viewmodels/report_success_view_model.dart';
import '../../widgets/app_menu_button.dart';

class ReportSuccessScreen extends StatefulWidget {
  const ReportSuccessScreen({super.key});

  @override
  State<ReportSuccessScreen> createState() => _ReportSuccessScreenState();
}

class _ReportSuccessScreenState extends State<ReportSuccessScreen> {
  final ReportSuccessViewModel viewModel = ReportSuccessViewModel();

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF5140EB);
    const background = Color(0xFFF8F9FD);
    final args = ModalRoute.of(context)?.settings.arguments;
    final map = args is Map<String, dynamic> ? args : null;
    final item = viewModel.reportedItem(map);

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Row(children: [AppMenuButton()]),
              const Spacer(),
              Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(color: Color(0xFFD1FAE5), shape: BoxShape.circle),
                child: Center(
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
                    child: const Icon(Icons.check, color: Colors.white, size: 48),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                ReportSuccessViewModel.title,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF182237)),
              ),
              const SizedBox(height: 10),
              const Text(
                ReportSuccessViewModel.subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.blueGrey, height: 1.4),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE0E4EF)),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: item.hasNetworkImage
                          ? Image.network(item.imageUrl, width: 54, height: 54, fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Image.asset(item.imageAsset, width: 54, height: 54, fit: BoxFit.cover))
                          : Image.asset(item.imageAsset, width: 54, height: 54, fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.inventory_2_outlined, size: 36, color: purple)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF182237))),
                          const SizedBox(height: 2),
                          Text(item.subtitle, style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: const Color(0xFFE8F8F0), borderRadius: BorderRadius.circular(6)),
                            child: Text(item.status, style: const TextStyle(fontSize: 10, color: Color(0xFF059669), fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFFEFEDFF), borderRadius: BorderRadius.circular(16)),
                child: const Row(
                  children: [
                    Icon(Icons.track_changes, color: purple, size: 22),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ReportSuccessViewModel.matchingTitle, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF182237))),
                          SizedBox(height: 2),
                          Text(ReportSuccessViewModel.matchingSubtitle, style: TextStyle(fontSize: 11, color: Colors.blueGrey)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: purple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  onPressed: () => viewModel.viewMatches(context),
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: const Text('View Items', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: TextButton(
                  onPressed: () => viewModel.goHome(context),
                  child: const Text('Go Home', style: TextStyle(color: purple, fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
