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
    final name = (stepData['itemName'] ?? 'Navy Herschel backpack')
        .toString()
        .trim();
    return name.isEmpty ? 'Navy Herschel backpack' : name;
  }

  String summaryDate(Map<String, dynamic> stepData) =>
      (stepData['dateFound'] ?? '8 Oct').toString().trim();

  String summaryTime(Map<String, dynamic> stepData) =>
      (stepData['timeFound'] ?? '10:20 AM').toString().trim();

  String summarySubtitle(Map<String, dynamic> stepData) =>
      '$selectedLocation · ${summaryDate(stepData)}, ${summaryTime(stepData)}';

  String summaryImageAsset(Map<String, dynamic> stepData) {
    final category = (stepData['category'] ?? 'Bags').toString().trim();
    return category == 'Bags'
        ? 'assets/images/backpack.png'
        : CampusItem.imageForCategory(category);
  }

  Future<void> submitFoundItem(Map<String, dynamic> stepData) async {
    if (isSubmitting) return;

    isSubmitting = true;
    notifyListeners();

    final itemName = summaryTitle(stepData);
    final data = <String, dynamic>{
      'itemName': itemName,
      'category': (stepData['category'] ?? 'Bags').toString().trim(),
      'color': (stepData['color'] ?? 'Navy blue').toString().trim(),
      'brand': (stepData['brand'] ?? 'Herschel').toString().trim(),
      'description': (stepData['description'] ??
              'Navy canvas backpack with tan straps. Found on the bench by the library entrance.')
          .toString()
          .trim(),
      'dateFound': (stepData['dateFound'] ?? '08 Oct 2026').toString().trim(),
      'timeFound': (stepData['timeFound'] ?? '10:20 AM').toString().trim(),
      'secretDetail': (stepData['secretDetail'] ?? '').toString().trim(),
      'locationFound': selectedLocation,
      'handoverOption': selectedHandover,
      'photoCount': (stepData['photoCount'] as int?) ?? 0,
      'photoNames': (stepData['photoNames'] is List)
          ? List<String>.from(stepData['photoNames'] as List)
          : <String>[],
    };

    try {
      await _reportsRepository.createReport(type: 'found', data: data);
      onSuccess?.call();
    } catch (e) {
      onMessage?.call('Found item submit karte waqt masla aaya: $e');
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }
}
