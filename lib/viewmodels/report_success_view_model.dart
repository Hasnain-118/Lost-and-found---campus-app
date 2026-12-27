import 'package:flutter/material.dart';

import '../models/campus_item.dart';

/// ViewModel for the Report Success screen.
class ReportSuccessViewModel {
  static const String title = 'Thank you for being honest!';
  static const String subtitle =
      'Your report is live. We\'ll help connect it with the right person.';

  CampusItem reportedItem(Map<String, dynamic>? args) {
    if (args != null) {
      final name = (args['itemName'] ?? '').toString().trim();
      final category = (args['category'] ?? '').toString().trim();
      final imageUrl = (args['imageUrl'] ?? '').toString().trim();
      if (name.isNotEmpty) {
        return CampusItem(
          id: (args['id'] ?? '').toString(),
          title: name,
          subtitle: (args['subtitle'] ?? 'Your report was submitted').toString(),
          status: (args['status'] ?? 'Found').toString(),
          category: category.isEmpty ? 'Others' : category,
          imageAsset: CampusItem.imageForCategory(category.isEmpty ? 'Others' : category),
          imageUrl: imageUrl,
        );
      }
    }
    return const CampusItem(
      id: '',
      title: 'Report submitted',
      subtitle: 'Your report is now saved in Firestore',
      status: 'Found',
      category: 'Others',
      imageAsset: 'assets/images/bag.png',
    );
  }

  static const String matchingTitle = 'Smart matching is on';
  static const String matchingSubtitle =
      'We\'ll compare your report with new reports in real time.';

  void viewMatches(BuildContext context) {
    Navigator.pushNamed(context, '/around-campus');
  }

  void goHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
  }
}
