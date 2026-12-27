import 'package:flutter/material.dart';

/// A candidate match for a lost report.
class MatchCandidate {
  const MatchCandidate({
    required this.title,
    required this.locationTime,
    required this.score,
    required this.subtitle,
    required this.imageAsset,
  });

  final String title;
  final String locationTime;
  final int score;
  final String subtitle;
  final String imageAsset;

  String get scoreLabel => '$score%';

  Color get scoreColor =>
      score >= 90 ? const Color(0xFF10B981) : const Color(0xFFF59E0B);
}
