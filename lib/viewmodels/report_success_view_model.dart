import 'package:flutter/foundation.dart';

import '../models/campus_item.dart';

/// ViewModel for the found-item report success screen.
class ReportSuccessViewModel extends ChangeNotifier {
  final String title = 'Thank you for being honest!';
  final String subtitle =
      'Your kindness matters. Your report is live,\nand we\'re looking for its owner.';

  final CampusItem reportedItem = const CampusItem(
    id: 'F-2084',
    title: 'Navy Herschel backpack',
    subtitle: 'Found report · F-2084',
    status: 'Found',
    category: 'Bags',
    imageAsset: 'assets/images/bagpack.png',
  );

  final String matchingTitle = 'Smart matching is on';
  final String matchingSubtitle =
      'We\'re comparing your report with lost items. We\'ll notify you when there\'s a possible match.';

  void viewMatches(void Function() navigate) => navigate();
  void goHome(void Function() navigate) => navigate();
}
