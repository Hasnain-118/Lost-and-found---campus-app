import 'package:cloud_firestore/cloud_firestore.dart';

/// A lost or found item displayed in campus feeds and browse screens.
class CampusItem {
  const CampusItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.category,
    required this.imageAsset,
    this.imageUrl = '',
    this.ownerId = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final String status;
  final String category;
  final String imageAsset;
  final String imageUrl;
  final String ownerId;

  bool get hasNetworkImage => imageUrl.trim().isNotEmpty;

  static String imageForCategory(String category) {
    switch (category.trim().toLowerCase()) {
      case 'bags':
        return 'assets/images/backpack.png';
      case 'electronics':
        return 'assets/images/phone.png';
      case 'keys':
      case 'id / cards':
        return 'assets/images/wallet.png';
      default:
        return 'assets/images/backpack.png';
    }
  }

  factory CampusItem.fromFoundDocument(
    String id,
    Map<String, dynamic> data,
  ) {
    final itemName = (data['itemName'] ?? 'Found item').toString().trim();
    final location = (data['locationFound'] ?? 'Campus').toString().trim();
    final timeFound = (data['timeFound'] ?? '').toString().trim();
    final category = (data['category'] ?? 'All items').toString().trim();
    final subtitle =
        timeFound.isNotEmpty ? '$location · $timeFound' : location;

    return CampusItem(
      id: id,
      title: itemName.isEmpty ? 'Found item' : itemName,
      subtitle: subtitle,
      status: 'Found',
      category: category,
      imageAsset: imageForCategory(category),
      imageUrl: (data['imageUrl'] ?? '').toString().trim(),
      ownerId: (data['userId'] ?? '').toString().trim(),
    );
  }

  factory CampusItem.fromLostDocument(
    String id,
    Map<String, dynamic> data,
  ) {
    final itemName = (data['itemName'] ?? 'Lost item').toString().trim();
    final location = (data['lastSeenLocation'] ?? 'Campus').toString().trim();
    final category = (data['category'] ?? 'All items').toString().trim();
    final subtitle = location.isNotEmpty
        ? 'Reported lost · $location'
        : 'Reported lost';

    return CampusItem(
      id: id,
      title: itemName.isEmpty ? 'Lost item' : itemName,
      subtitle: subtitle,
      status: 'Lost',
      category: category,
      imageAsset: imageForCategory(category),
      imageUrl: (data['imageUrl'] ?? '').toString().trim(),
      ownerId: (data['userId'] ?? '').toString().trim(),
    );
  }

  static Map<String, dynamic> fromSnapshotData(dynamic raw) {
    if (raw == null) return <String, dynamic>{};
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return <String, dynamic>{};
  }

  static DateTime timestampToDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
