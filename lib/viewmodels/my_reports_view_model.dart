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

  static final List<ReportItem> sampleReports = [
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

  /// The list shown when the live stream has no data yet (preview).
  List<ReportItem> previewReports(List<ReportItem> liveReports) {
    if (liveReports.isNotEmpty || isSignedIn) return liveReports;
    return sampleReports;
  }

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
