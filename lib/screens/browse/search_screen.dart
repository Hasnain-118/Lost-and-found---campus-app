import 'package:flutter/material.dart';

import '../../models/report_item.dart';
import '../../viewmodels/search_view_model.dart';
import '../../widgets/app_menu_button.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final SearchViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = SearchViewModel();
    viewModel.addListener(_onChanged);
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    viewModel.removeListener(_onChanged);
    viewModel.dispose();
    super.dispose();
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
        leading: const AppMenuButton(),
        title: const Text(
          'Search',
          style: TextStyle(color: Color(0xFF182237), fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: viewModel.searchController,
                onChanged: viewModel.setQuery,
                decoration: InputDecoration(
                  hintText: 'Search by item, location, category...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: viewModel.searchController.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            viewModel.searchController.clear();
                            viewModel.setQuery('');
                          },
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE0E4EF)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE0E4EF)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: viewModel.selectedCategory,
                      decoration: _decoration('Category'),
                      items: SearchViewModel.categoryOptions
                          .map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) => viewModel.setCategory(v ?? 'All'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: viewModel.selectedStatus,
                      decoration: _decoration('Status'),
                      items: SearchViewModel.statusOptions
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) => viewModel.setStatus(v ?? 'All'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(onPressed: viewModel.resetFilters, child: const Text('Reset filters')),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: StreamBuilder<List<ReportItem>>(
                  stream: viewModel.reportsStream,
                  builder: (context, snapshot) {
                    final all = snapshot.data ?? const <ReportItem>[];
                    final results = viewModel.filtered(all);

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (results.isEmpty) {
                      return const Center(
                        child: Text('No matching items found.', style: TextStyle(color: Colors.blueGrey)),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${results.length} result${results.length == 1 ? '' : 's'}',
                            style: const TextStyle(fontSize: 12, color: Colors.blueGrey, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Expanded(
                          child: ListView.builder(
                            itemCount: results.length,
                            itemBuilder: (context, index) {
                              final item = results[index];
                              final isFound = !item.isLost && !item.isReturned;
                              final isLost = item.isLost && !item.isReturned;
                              final badgeColor = item.isReturned
                                  ? const Color(0xFF059669)
                                  : (isFound ? const Color(0xFF059669) : const Color(0xFFE65100));
                              final badgeBg = item.isReturned
                                  ? const Color(0xFFE8F8F0)
                                  : (isFound ? const Color(0xFFE8F8F0) : const Color(0xFFFFF3E0));
                              final badgeLabel = item.isReturned ? 'Returned' : (isLost ? 'Lost' : 'Found');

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
                                              width: 56,
                                              height: 56,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) => Image.asset(
                                                item.imageAsset, width: 56, height: 56, fit: BoxFit.cover),
                                            )
                                          : Image.asset(
                                              item.imageAsset,
                                              width: 56,
                                              height: 56,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) => Container(
                                                width: 56, height: 56, color: const Color(0xFFEFEDFF),
                                                child: const Icon(Icons.inventory_2_outlined, color: purple),
                                              ),
                                            ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(item.itemName,
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF182237))),
                                          const SizedBox(height: 2),
                                          Text(item.subtitle,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
                                          const SizedBox(height: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(8)),
                                            child: Text(badgeLabel, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: badgeColor)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E4EF))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E4EF))),
    );
  }
}
