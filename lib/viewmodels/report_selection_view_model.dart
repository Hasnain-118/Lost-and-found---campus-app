import 'package:flutter/foundation.dart';

/// ViewModel for the Report Selection screen.
///
/// Owns the two report flow descriptors and the campus impact message;
/// route navigation is performed by the View.
class ReportSelectionViewModel extends ChangeNotifier {
  final String heading = 'How can we help?';
  final String subtitle =
      'Every report brings someone one step closer to their belongings.';
  final String campusMessage =
      'You’re in good company\n128 items returned by your campus this month.';

  final List<ReportFlowOption> options = const [
    ReportFlowOption(
      title: 'I Lost Something',
      description:
          'Tell us what’s missing. We’ll look for a match across campus.',
      route: '/report-lost',
    ),
    ReportFlowOption(
      title: 'I Found Something',
      description:
          'Share a photo and a few details. Help it get back to its owner.',
      route: '/report-step1',
    ),
  ];
}

class ReportFlowOption {
  const ReportFlowOption({
    required this.title,
    required this.description,
    required this.route,
  });

  final String title;
  final String description;
  final String route;
}
