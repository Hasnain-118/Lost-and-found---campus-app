import 'package:flutter/foundation.dart';

import '../models/campus_item.dart';

/// ViewModel for the Report Scanning / Submitted screen.
class ReportScanningViewModel extends ChangeNotifier {
  final String heading = 'We’re scanning found\nitems...';
  final String subtitle =
      'You’re not searching alone. We’ll notify you as soon as a likely match appears.';

  final CampusItem reportedItem = const CampusItem(
    id: 'L-1084',
    title: 'Your lost item',
    subtitle: 'Report L-1084 · Library · 10:00 AM',
    status: 'Lost',
    category: 'Bags',
    imageAsset: 'assets/images/backpack.png',
  );

  final double progressValue = 0.65;
  final String progressLabel = 'Loading state · comparing details';
  final String progressSubtitle =
      'Checking category, color, location, and description.';

  final String emptyTitle = 'No matches yet';
  final String emptySubtitle =
      'Your search stays active. New reports are checked automatically.';
}
