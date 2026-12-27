import 'package:flutter/material.dart';

import '../models/report_item.dart';
import '../services/reports_repository.dart';

/// ViewModel for the Search screen.
class SearchViewModel extends ChangeNotifier {
  SearchViewModel({ReportsRepository? reportsRepository})
      : _reportsRepository = reportsRepository ?? FirestoreReportsRepository();

  final ReportsRepository _reportsRepository;

  final TextEditingController searchController = TextEditingController();

  String selectedCategory = 'All';
  String selectedStatus = 'All';

  static const List<String> categoryOptions = [
    'All',
    'Bags',
    'Electronics',
    'Keys',
    'ID / Cards',
    'Books',
    'Clothing',
    'Accessories',
    'Others',
  ];
  static const List<String> statusOptions = ['All', 'Lost', 'Found', 'Returned'];

  Stream<List<ReportItem>> get reportsStream => _reportsRepository.watchAllReports();

  void setCategory(String value) {
    selectedCategory = value;
    notifyListeners();
  }

  void setStatus(String value) {
    selectedStatus = value;
    notifyListeners();
  }

  void setQuery(String _) {
    notifyListeners();
  }

  void resetFilters() {
    selectedCategory = 'All';
    selectedStatus = 'All';
    searchController.clear();
    notifyListeners();
  }

  List<ReportItem> filtered(List<ReportItem> all) {
    final q = searchController.text.trim().toLowerCase();
    return all.where((r) {
      final matchesQuery = q.isEmpty ||
          r.itemName.toLowerCase().contains(q) ||
          r.location.toLowerCase().contains(q) ||
          r.category.toLowerCase().contains(q) ||
          r.description.toLowerCase().contains(q) ||
          r.brand.toLowerCase().contains(q);
      final matchesCategory = selectedCategory == 'All' || r.category.toLowerCase() == selectedCategory.toLowerCase();
      final matchesStatus = selectedStatus == 'All' ||
          (selectedStatus == 'Lost' && r.isLost && !r.isReturned) ||
          (selectedStatus == 'Found' && !r.isLost && !r.isReturned) ||
          (selectedStatus == 'Returned' && r.isReturned);
      return matchesQuery && matchesCategory && matchesStatus;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
