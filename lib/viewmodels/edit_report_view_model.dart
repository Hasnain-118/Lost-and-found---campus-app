import 'package:flutter/material.dart';

import '../models/report_item.dart';
import '../services/reports_repository.dart';

/// ViewModel for the Edit Report screen.
///
/// Owns the form state (controllers, category, color, status,
/// offerReward switch) and the save call through
/// [ReportsRepository.updateReport].
class EditReportViewModel extends ChangeNotifier {
  EditReportViewModel({
    required ReportItem report,
    ReportsRepository? repository,
  })  : report = report,
        _repository = repository ?? FirestoreReportsRepository() {
    final r = report;
    itemNameController = TextEditingController(text: r.itemName);
    brandController = TextEditingController(text: r.brand);
    descriptionController = TextEditingController(text: r.description);
    locationController = TextEditingController(text: r.location);
    dateController = TextEditingController(text: r.date);
    timeController = TextEditingController(text: r.time);
    secretDetailController = TextEditingController(text: r.secretDetail);
    category = r.category.isEmpty ? 'Bags' : r.category;
    color = r.color.isEmpty ? 'Navy blue' : r.color;
    status = _normalisedStatus(r);
    offerReward = r.offerReward;
  }

  final ReportItem report;
  final ReportsRepository _repository;

  final formKey = GlobalKey<FormState>();

  late final TextEditingController itemNameController;
  late final TextEditingController brandController;
  late final TextEditingController descriptionController;
  late final TextEditingController locationController;
  late final TextEditingController dateController;
  late final TextEditingController timeController;
  late final TextEditingController secretDetailController;

  late String category;
  late String color;
  late String status;
  late bool offerReward;
  bool isSaving = false;

  static const _baseCategories = <String>[
    'Bags',
    'Electronics',
    'Keys',
    'ID / Cards',
    'Books',
    'Clothing',
    'Accessories',
    'Others',
  ];

  static const _baseColors = <String>[
    'Navy blue',
    'Black',
    'Red',
    'White',
    'Grey',
    'Brown',
    'Green',
    'Other',
  ];

  List<String> get categoryOptions {
    final values = List<String>.from(_baseCategories);
    if (!values.contains(category)) values.add(category);
    return values;
  }

  List<String> get colorOptions {
    final values = List<String>.from(_baseColors);
    if (!values.contains(color)) values.add(color);
    return values;
  }

  List<String> get statusOptions {
    final values = List<String>.from(
      report.isLost ? <String>['open', 'returned'] : <String>['reported', 'handover planned', 'returned'],
    );
    if (!values.contains(status)) values.add(status);
    return values;
  }

  String statusLabel(String value) {
    switch (value) {
      case 'open':
        return 'Searching';
      case 'reported':
        return 'Reported';
      case 'handover planned':
        return 'Handover planned';
      case 'returned':
        return 'Returned';
      default:
        if (value.isEmpty) return value;
        return value[0].toUpperCase() + value.substring(1);
    }
  }

  String? requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    return null;
  }

  void setCategory(String value) {
    category = value;
    notifyListeners();
  }

  void setColor(String value) {
    color = value;
    notifyListeners();
  }

  void setStatus(String value) {
    status = value;
    notifyListeners();
  }

  void setOfferReward(bool value) {
    offerReward = value;
    notifyListeners();
  }

  String _normalisedStatus(ReportItem r) {
    final raw = r.status.trim().toLowerCase();
    if (raw.isEmpty) return r.isLost ? 'open' : 'reported';
    if (raw == 'searching') return 'open';
    if (raw == 'handover planned') return 'handover planned';
    return raw;
  }

  Future<bool> save() async {
    if (isSaving || !formKey.currentState!.validate()) return false;

    isSaving = true;

    final updated = ReportItem(
      id: report.id,
      type: report.type,
      itemName: itemNameController.text.trim(),
      category: category,
      color: color,
      brand: brandController.text.trim(),
      description: descriptionController.text.trim(),
      location: locationController.text.trim(),
      date: dateController.text.trim(),
      time: timeController.text.trim(),
      status: status,
      offerReward: offerReward,
      secretDetail: secretDetailController.text.trim(),
      handoverOption: report.handoverOption,
      createdAt: report.createdAt,
      imageAsset: ReportItem.imageForCategory(category),
      imageUrl: report.imageUrl,
    );

    try {
      await _repository.updateReport(updated);
      return true;
    } catch (_) {
      return false;
    } finally {
      isSaving = false;
    }
  }

  @override
  void dispose() {
    itemNameController.dispose();
    brandController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    dateController.dispose();
    timeController.dispose();
    secretDetailController.dispose();
    super.dispose();
  }
}
