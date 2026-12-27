import 'package:cloud_firestore/cloud_firestore.dart';

/// A single lost/found report shown in the "My reports" screen and edited by
/// the edit form.
///
/// Lost and found reports live in two Firestore collections with slightly
/// different field names. This model normalises both shapes so the UI can work
/// with one type.
class ReportItem {
  const ReportItem({
    required this.id,
    required this.type,
    required this.itemName,
    required this.category,
    required this.color,
    required this.brand,
    required this.description,
    required this.location,
    required this.date,
    required this.time,
    required this.status,
    required this.offerReward,
    required this.secretDetail,
    required this.handoverOption,
    required this.createdAt,
    required this.imageAsset,
    this.subtitleOverride = '',
    this.isSample = false,
  });

  final String id;

  /// Either `lost` or `found`.
  final String type;
  final String itemName;
  final String category;
  final String color;
  final String brand;

  /// Lost reports store this as `uniqueIdentifiers`; found reports store it as
  /// `description`.
  final String description;
  final String location;
  final String date;
  final String time;
  final String status;
  final bool offerReward;
  final String secretDetail;
  final String handoverOption;
  final DateTime createdAt;
  final String imageAsset;

  /// Used by the built-in preview reports that have a ready-made subtitle.
  final String subtitleOverride;

  /// Preview reports cannot be edited or deleted in Firestore.
  final bool isSample;

  bool get isLost => type != 'found';

  bool get isReturned => status.trim().toLowerCase() == 'returned';

  String get displayType => isLost ? 'Lost' : 'Found';

  String get displayStatus {
    switch (status.trim().toLowerCase()) {
      case 'open':
      case 'searching':
        return 'Searching';
      case 'reported':
        return 'Reported';
      case 'returned':
        return 'Returned';
      case 'handover planned':
        return 'Handover planned';
      default:
        final value = status.trim();
        if (value.isEmpty) return isLost ? 'Searching' : 'Reported';
        return value[0].toUpperCase() + value.substring(1);
    }
  }

  String get subtitle {
    if (subtitleOverride.isNotEmpty) return subtitleOverride;

    final parts = <String>[
      if (location.isNotEmpty) location,
      if (date.isNotEmpty) date,
      if (time.isNotEmpty) time,
    ];
    return parts.join(' · ');
  }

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
        return 'assets/images/bag.png';
    }
  }

  factory ReportItem.fromMap(String id, Map<String, dynamic> data) {
    final rawType = (data['type'] ?? '').toString().trim().toLowerCase();
    final type = rawType == 'found' ? 'found' : 'lost';
    final category = (data['category'] ?? '').toString().trim();

    final rawStatus =
        (data['status'] ?? (type == 'found' ? 'reported' : 'open'))
            .toString()
            .trim();

    return ReportItem(
      id: id,
      type: type,
      itemName: _text(data['itemName'], 'Untitled item'),
      category: category,
      color: (data['color'] ?? '').toString().trim(),
      brand: (data['brand'] ?? '').toString().trim(),
      description: _text(data['description'] ?? data['uniqueIdentifiers'], ''),
      location: _text(
        data['locationFound'] ?? data['lastSeenLocation'],
        'Campus',
      ),
      date: _text(data['dateFound'] ?? data['lastSeenDate'], ''),
      time: _text(data['timeFound'] ?? data['lastSeenTime'], ''),
      status: rawStatus,
      offerReward: data['offerReward'] == true,
      secretDetail: (data['secretDetail'] ?? '').toString().trim(),
      handoverOption: (data['handoverOption'] ?? '').toString().trim(),
      createdAt: _dateTime(data['createdAt']),
      imageAsset: imageForCategory(category),
    );
  }

  factory ReportItem.fromFirestore(String id, Map<String, dynamic>? data) {
    return ReportItem.fromMap(id, data ?? <String, dynamic>{});
  }

  factory ReportItem.sample({
    required String id,
    required String title,
    required String subtitle,
    required String type,
    required String status,
    required String image,
  }) {
    return ReportItem(
      id: id,
      type: type.trim().toLowerCase() == 'found' ? 'found' : 'lost',
      itemName: title,
      category: '',
      color: '',
      brand: '',
      description: '',
      location: '',
      date: '',
      time: '',
      status: status,
      offerReward: false,
      secretDetail: '',
      handoverOption: '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      imageAsset: image,
      subtitleOverride: subtitle,
      isSample: true,
    );
  }

  static String _text(dynamic value, String fallback) {
    final text = (value ?? '').toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static DateTime _dateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
