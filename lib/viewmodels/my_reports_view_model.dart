import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../models/report_item.dart';
import '../services/reports_repository.dart';

/// ViewModel for the My Reports screen.
///
/// Owns the repository, the live reports stream, the filter selection
/// and the derived counts. The View only renders what the ViewModel
/// exposes.
class MyReportsViewModel extends ChangeNotifier {
  MyReportsViewModel({ReportsRepository? repository})
      : _repository = repository ?? FirestoreReportsRepository();

  final ReportsRepository _repository;

  Stream<List<ReportItem>> get reportsStream => _repository.watchReports();

  bool get isSignedIn {
    if (Firebase.apps.isEmpty) return false;
    try {
      return FirebaseAuth.instance.currentUser != null;
    } catch (_) {
      return false;
    }
  }

  int _selectedFilter = 0;

  int get selectedFilter => _selectedFilter;

  void setSelectedFilter(int value) {
    if (_selectedFilter == value) return;
    _selectedFilter = value;
    notifyListeners();
  }

  List<ReportItem> applyFilter(List<ReportItem> allReports) {
    switch (_selectedFilter) {
      case 0:
        return allReports.where((report) => report.isLost).toList();
      case 1:
        return allReports.where((report) => !report.isLost).toList();
      default:
        return allReports.where((report) => report.isReturned).toList();
    }
  }

  int countLost(List<ReportItem> allReports) =>
      allReports.where((report) => report.isLost).length;

  int countFound(List<ReportItem> allReports) =>
      allReports.where((report) => !report.isLost).length;

  int countReturned(List<ReportItem> allReports) =>
      allReports.where((report) => report.isReturned).length;

  ReportsRepository get repository => _repository;

  Future<bool> deleteReport(ReportItem report) async {
    try {
      await _repository.deleteReport(report);
      return true;
    } catch (_) {
      return false;
    }
  }
}
