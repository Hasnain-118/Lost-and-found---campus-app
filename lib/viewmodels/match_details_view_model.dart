import 'package:flutter/foundation.dart';

import '../models/campus_item.dart';

/// ViewModel for the Match Details screen.
class MatchDetailsViewModel extends ChangeNotifier {
  final CampusItem lostItem = const CampusItem(
    id: 'lost-compare',
    title: 'Navy Herschel backpack',
    subtitle: 'Library · 8 Oct',
    status: 'Lost',
    category: 'Bags',
    imageAsset: 'assets/images/bagpack.png',
  );

  final CampusItem foundItem = const CampusItem(
    id: 'found-compare',
    title: 'iphone 14 pro max',
    subtitle: 'Cafe · 10 Oct',
    status: 'Found',
    category: 'Electronics',
    imageAsset: 'assets/images/phone.png',
  );

  final String matchScore = '94%';
  final String matchHeadline = 'A strong match';
  final String matchSubtitle =
      'These reports share the details that matter.';
  final String footnote =
      'Overall score also considers brand and unique details. Your answers help the finder confirm ownership.';

  final List<MatchScoreFactor> scoreBreakdown = const [
    MatchScoreFactor(label: 'Category', value: 1.0, percentage: '100%'),
    MatchScoreFactor(label: 'Color', value: 0.95, percentage: '95%'),
    MatchScoreFactor(label: 'Location', value: 0.80, percentage: '80%'),
    MatchScoreFactor(label: 'Description', value: 0.70, percentage: '70%'),
  ];
}

class MatchScoreFactor {
  const MatchScoreFactor({
    required this.label,
    required this.value,
    required this.percentage,
  });

  final String label;
  final double value;
  final String percentage;
}
