import 'package:flutter/material.dart';

import '../../models/campus_item.dart';
import '../../viewmodels/around_campus_view_model.dart';
import '../../widgets/app_menu_button.dart';
import '../../widgets/custom_bottom_nav.dart';

class AroundCampusScreen extends StatefulWidget {
  const AroundCampusScreen({super.key});

  @override
  State<AroundCampusScreen> createState() => _AroundCampusScreenState();
}

class _AroundCampusScreenState extends State<AroundCampusScreen> {
  late final AroundCampusViewModel viewModel;
  int _selectedFilterIndex = 0;

  @override
  void initState() {
    super.initState();
    viewModel = AroundCampusViewModel();
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF5140EB);
    const background = Color(0xFFF8F9FD);
    final filter = AroundCampusViewModel.filters[_selectedFilterIndex];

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
          'Around campus',
          style: TextStyle(
            color: Color(0xFF182237),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: const [AppMenuButton()],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(AroundCampusViewModel.filters.length, (index) {
                    final isSelected = _selectedFilterIndex == index;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedFilterIndex = index),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFEFEDFF) : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? const Color(0xFFEFEDFF) : const Color(0xFFE0E4EF),
                            ),
                          ),
                          child: Text(
                            AroundCampusViewModel.filters[index],
                            style: TextStyle(
                              color: isSelected ? purple : Colors.blueGrey,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder<List<CampusItem>>(
                stream: viewModel.watchItems(filter),
                builder: (context, snapshot) {
                  final items = snapshot.data ?? const <CampusItem>[];
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (items.isEmpty) {
                    return const Center(child: Text('No items found yet.', style: TextStyle(color: Colors.blueGrey)));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final isFound = item.status.toLowerCase() == 'found';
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
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: item.hasNetworkImage
                                  ? Image.network(
                                      item.imageUrl,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => Image.asset(
                                        item.imageAsset, width: 60, height: 60, fit: BoxFit.cover,
                                      ),
                                    )
                                  : Image.asset(
                                      item.imageAsset,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => Container(
                                        width: 60, height: 60, color: const Color(0xFFECEAF8),
                                        child: const Icon(Icons.inventory_2_outlined, color: purple),
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Color(0xFF182237),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(item.subtitle, style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isFound ? const Color(0xFFE8F8F0) : const Color(0xFFFFF3E0),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      item.status,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: isFound ? const Color(0xFF059669) : const Color(0xFFE65100),
                                      ),
                                    ),
                                  ),
                                ],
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
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: null),
    );
  }
}
