import 'package:flutter/foundation.dart';

import '../models/match_candidate.dart';

/// ViewModel for the Possible Matches screen.
class PossibleMatchesViewModel extends ChangeNotifier {
  final String subtitle = 'For your navy Herschel backpack';
  final String sortLabel = 'Best match first';
  final String footnote =
      'A match is a clue, not a guarantee. Verify before claiming.';

  final List<MatchCandidate> matches = const [
    MatchCandidate(
      title: 'Navy Herschel backpack',
      locationTime: 'Central Library · 10:20 AM',
      score: 94,
      subtitle: 'Same color, category, and location',
      imageAsset: 'assets/images/backpack.png',
    ),
    MatchCandidate(
      title: 'Navy canvas backpack',
      locationTime: 'Block A · Yesterday',
      score: 78,
      subtitle: 'Same category and similar color',
      imageAsset: 'assets/images/backpack.png',
    ),
    MatchCandidate(
      title: 'Blue student backpack',
      locationTime: 'Cafeteria · 6 Oct',
      score: 61,
      subtitle: 'Same category; nearby location',
      imageAsset: 'assets/images/backpack.png',
    ),
  ];

  String get matchCountLabel => '${matches.length} matches';
}
