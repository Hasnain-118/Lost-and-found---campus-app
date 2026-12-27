import 'package:flutter/foundation.dart';

import '../models/profile_summary.dart';

/// ViewModel for the Profile screen.
class ProfileViewModel extends ChangeNotifier {
  static const ProfileSummary summary = ProfileSummary(
    fullName: 'Junaid Sarwar',
    departmentAndId: 'Software engineering · Fa24-BSE-067',
    verificationLabel: 'Verified campus member',
    itemsReturned: '4',
    reports: '7',
    trustScore: '98%',
    filterChips: ['My Lost · 2', 'My Found · 3', 'Returned · 4'],
    selectedFilterIndex: 2,
    recentReports: [
      ProfileReport(
        title: 'Navy Herschel backpack',
        subtitle: 'Library Desk · Today, 2:35 PM',
        status: 'Returned',
        imageAsset: 'assets/images/bag.png',
      ),
      ProfileReport(
        title: 'University ID card',
        subtitle: 'Security Office · 6 Oct',
        status: 'Returned',
        imageAsset: 'assets/images/wallet.png',
      ),
      ProfileReport(
        title: 'Sage insulated bottle',
        subtitle: 'Sports Complex · 2 Oct',
        status: 'Returned',
        imageAsset: 'assets/images/bottle.png',
      ),
    ],
  );

  int _selectedFilterIndex = summary.selectedFilterIndex;
  int get selectedFilterIndex => _selectedFilterIndex;

  static const String footerMessage =
      'A little care, a closer campus. Thanks for being part of it.';

  ProfileSummary get profile => ProfileSummary(
        fullName: summary.fullName,
        departmentAndId: summary.departmentAndId,
        verificationLabel: summary.verificationLabel,
        itemsReturned: summary.itemsReturned,
        reports: summary.reports,
        trustScore: summary.trustScore,
        filterChips: summary.filterChips,
        selectedFilterIndex: _selectedFilterIndex,
        recentReports: summary.recentReports,
      );

  void selectFilter(int index) {
    if (index < 0 || index >= summary.filterChips.length) return;
    _selectedFilterIndex = index;
    notifyListeners();
  }
}
