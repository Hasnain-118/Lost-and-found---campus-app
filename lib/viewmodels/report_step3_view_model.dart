import 'package:flutter/foundation.dart';

import '../models/campus_item.dart';
import '../services/reports_repository.dart';

/// ViewModel for step 3 of the found-item report wizard
/// (location, handover and final submission).
class ReportStep3ViewModel extends ChangeNotifier {
  ReportStep3ViewModel({
    ReportsRepository? reportsRepository,
    this.onSuccess,
    this.onMessage,
  }) : _reportsRepository = reportsRepository ?? FirestoreReportsRepository();

  final ReportsRepository _reportsRepository;
  final VoidCallback? onSuccess;
  final void Function(String message)? onMessage;

  static const List<String> locations = [
    'Central Library',
    'Cafeteria',
    'Block A',
  ];

  static const List<String> locationChips = [
    'Library',
    'Cafeteria',
    'Block A',
  ];

  static const List<String> handoverOptions = [
    'I\'ll keep it',
    'Handed to Security Office',
  ];

  String selectedLocation = 'Central Library';
  String selectedHandover = 'I\'ll keep it';
  bool isSubmitting = false;

  String chipToLocation(String chip) =>
      chip == 'Library' ? 'Central Library' : chip;

  void selectLocation(String location) {
    selectedLocation = location;
    notifyListeners();
  }

  void selectHandover(String handover) {
    selectedHandover = handover;
    notifyListeners();
  }

  String summaryTitle(Map<String, dynamic> stepData) {
    final name = (stepData['itemName'] ?? '').toString().trim();
    return name.isEmpty ? 'Found item' : name;
  }

  String summaryDate(Map<String, dynamic> stepData) =>
      (stepData['dateFound'] ?? '').toString().trim();

  String summaryTime(Map<String, dynamic> stepData) =>
      (stepData['timeFound'] ?? '').toString().trim();

  String summarySubtitle(Map<String, dynamic> stepData) {
    final parts = <String>[
      selectedLocation,
      if (summaryDate(stepData).isNotEmpty) summaryDate(stepData),
      if (summaryTime(stepData).isNotEmpty) summaryTime(stepData),
    ];
    return parts.join(' · ');
  }

  String summaryImageAsset(Map<String, dynamic> stepData) {
    final category = (stepData['category'] ?? 'Others').toString().trim();
    return CampusItem.imageForCategory(category);
  }

  String summaryImageUrl(Map<String, dynamic> stepData) {
    return (stepData['imageUrl'] ?? '').toString().trim();
  }

  Future<void> submitFoundItem(Map<String, dynamic> stepData) async {
    if (isSubmitting) return;

    isSubmitting = true;
    notifyListeners();

    final itemName = summaryTitle(stepData);
    final data = <String, dynamic>{
      'itemName': itemName,
      'category': (stepData['category'] ?? '').toString().trim(),
      'color': (stepData['color'] ?? '').toString().trim(),
      'brand': (stepData['brand'] ?? '').toString().trim(),
      'description': (stepData['description'] ?? '').toString().trim(),
      'dateFound': (stepData['dateFound'] ?? '').toString().trim(),
      'timeFound': (stepData['timeFound'] ?? '').toString().trim(),
      'secretDetail': (stepData['secretDetail'] ?? '').toString().trim(),
      'locationFound': selectedLocation,
      'handoverOption': selectedHandover,
      'photoCount': (stepData['photoCount'] as int?) ?? 0,
      'photoNames': (stepData['photoNames'] is List)
          ? List<String>.from(stepData['photoNames'] as List)
          : <String>[],
      'imageUrl': (stepData['imageUrl'] ?? '').toString().trim(),
      'imageUrls': (stepData['imageUrls'] is List)
          ? List<String>.from((stepData['imageUrls'] as List).map((e) => e.toString()))
          : <String>[],
    };

    try {
      await _reportsRepository.createReport(type: 'found', data: data);
      onSuccess?.call();
    } catch (e) {
      onMessage?.call('Could not submit found item: $e');
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }
}
