import 'package:flutter/foundation.dart';

import '../models/match_candidate.dart';

/// ViewModel for the Possible Matches screen.
class PossibleMatchesViewModel extends ChangeNotifier {
  final String subtitle = 'Possible matches for your report';
  final String sortLabel = 'Best match first';
  final String footnote =
      'A match is a clue, not a guarantee. Verify before claiming.';

  final List<MatchCandidate> matches = const [
    MatchCandidate(
      title: 'Campus item',
      locationTime: 'Central Library · 10:20 AM',
      score: 94,
      subtitle: 'Similar details',
      imageAsset: 'assets/images/backpack.png',
    ),
    MatchCandidate(
      title: 'Campus item',
      locationTime: 'Block A · Yesterday',
      score: 78,
      subtitle: 'Similar details',
      imageAsset: 'assets/images/backpack.png',
    ),
    MatchCandidate(
      title: 'Campus item',
      locationTime: 'Cafeteria · 6 Oct',
      score: 61,
      subtitle: 'Similar details',
      imageAsset: 'assets/images/backpack.png',
    ),
  ];

  String get matchCountLabel => '${matches.length} matches';
}
