import 'package:flutter/material.dart';

import '../../models/report_item.dart';
import '../../services/reports_repository.dart';
import '../../viewmodels/categories_view_model.dart';
import '../../widgets/app_menu_button.dart';
import '../../widgets/custom_bottom_nav.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late final CategoriesViewModel viewModel;
  late final ReportsRepository _repository;

  @override
  void initState() {
    super.initState();
    viewModel = CategoriesViewModel();
    _repository = FirestoreReportsRepository();
  }

  int _countForCategory(List<ReportItem> items, String categoryName) {
    final target = categoryName.toLowerCase();
    return items.where((item) {
      final c = item.category.toLowerCase();
      if (target == 'wallets') return c == 'wallets';
      return c == target;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF5140EB);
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
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Browse categories',
              style: TextStyle(color: Color(0xFF182237), fontWeight: FontWeight.bold, fontSize: 20),
            ),
            Text(
              'Find a little of everything on campus',
              style: TextStyle(color: Colors.blueGrey, fontSize: 13),
            ),
          ],
        ),
        actions: const [AppMenuButton()],
      ),
      body: StreamBuilder<List<ReportItem>>(
        stream: _repository.watchAllReports(),
        builder: (context, snapshot) {
          final all = snapshot.data ?? const <ReportItem>[];
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Choose a category to explore lost and found items.',
                  style: TextStyle(color: Colors.blueGrey, fontSize: 14),
                ),
                const SizedBox(height: 20),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: viewModel.categories.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.80,
                  ),
                  itemBuilder: (context, index) {
                    final item = viewModel.categories[index];
                    final count = _countForCategory(all, item.name);
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE0E4EF)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item.icon, size: 40, color: purple),
                          const SizedBox(height: 10),
                          Text(
                            item.name,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF182237)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$count item${count == 1 ? '' : 's'}',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: const Color(0xFFEFEDFF), borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome, color: purple, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(viewModel.tipTitle, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF182237))),
                            const SizedBox(height: 2),
                            Text(viewModel.tipSubtitle, style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: null),
    );
  }
}
