/// A returned/lost/found report preview shown on the Profile screen.
class ProfileReport {
  const ProfileReport({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.imageAsset,
  });

  final String title;
  final String subtitle;
  final String status;
  final String imageAsset;
}

/// Profile identity, stats and report previews.
class ProfileSummary {
  const ProfileSummary({
    required this.fullName,
    required this.departmentAndId,
    required this.verificationLabel,
    required this.itemsReturned,
    required this.reports,
    required this.trustScore,
    required this.filterChips,
    required this.selectedFilterIndex,
    required this.recentReports,
  });

  final String fullName;
  final String departmentAndId;
  final String verificationLabel;
  final String itemsReturned;
  final String reports;
  final String trustScore;
  final List<String> filterChips;
  final int selectedFilterIndex;
  final List<ProfileReport> recentReports;
}
