import 'package:flutter/foundation.dart';

import '../models/campus_item.dart';
import '../models/report_item.dart';
import '../services/auth_repository.dart';
import '../services/campus_feed_repository.dart';
import '../services/reports_repository.dart';

/// ViewModel for the Home screen.
///
/// Owns the greeting, category chips and live Firestore streams for recently
/// found/lost items and dashboard stats.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    AuthRepository? authRepository,
    CampusFeedRepository? feedRepository,
    ReportsRepository? reportsRepository,
  })  : _authRepository = authRepository ?? FirebaseAuthRepository(),
        _feedRepository = feedRepository ?? FirestoreCampusFeedRepository(),
        _reportsRepository = reportsRepository ?? FirestoreReportsRepository();

  final AuthRepository _authRepository;
  final CampusFeedRepository _feedRepository;
  final ReportsRepository _reportsRepository;

  static const List<String> categories = [
    'All items',
    'Bags',
    'Electronics',
    'Keys',
  ];

  int _selectedCategoryIndex = 0;
  int get selectedCategoryIndex => _selectedCategoryIndex;
  String get selectedCategory => categories[_selectedCategoryIndex];

  String get greetingName => _authRepository.greetingName;

  Stream<List<CampusItem>> get foundItemsStream =>
      _feedRepository.watchRecentFoundItems(limit: 20);

  Stream<List<CampusItem>> get lostItemsStream =>
      _feedRepository.watchRecentLostItems(limit: 20);

  Stream<List<ReportItem>> get allReportsStream => _reportsRepository.watchAllReports();

  void selectCategory(int index) {
    if (index < 0 || index >= categories.length) return;
    _selectedCategoryIndex = index;
    notifyListeners();
  }

  List<CampusItem> visibleFoundCards(List<CampusItem> liveItems) {
    final items = _filterByCategory(liveItems);
    return items.take(2).toList();
  }

  CampusItem? resolveMatchCard(List<CampusItem> latestLostItems) {
    final items = _filterByCategory(latestLostItems);
    if (items.isEmpty) return null;
    return items.first;
  }

  List<CampusItem> _filterByCategory(List<CampusItem> items) {
    if (_selectedCategoryIndex == 0) return items;
    final selected = selectedCategory.toLowerCase();
    return items.where((item) => item.category.toLowerCase() == selected).toList();
  }

  int totalReports(List<ReportItem> all) => all.length;
  int lostCount(List<ReportItem> all) => all.where((r) => r.isLost && !r.isReturned).length;
  int foundCount(List<ReportItem> all) => all.where((r) => !r.isLost && !r.isReturned).length;
  int returnedCount(List<ReportItem> all) => all.where((r) => r.isReturned).length;
}
