import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/reports_repository.dart';

/// ViewModel for the Report a Lost Item screen.
///
/// Owns the form controllers, photo selection, reward switch and submission
/// through [ReportsRepository]. Snackbar/navigation are callbacks.
class ReportLostItemViewModel extends ChangeNotifier {
  ReportLostItemViewModel({
    ReportsRepository? reportsRepository,
    ImagePicker? picker,
    this.onSuccess,
    this.onMessage,
  })  : _reportsRepository = reportsRepository ?? FirestoreReportsRepository(),
        _picker = picker ?? ImagePicker();

  final ReportsRepository _reportsRepository;
  final ImagePicker _picker;
  final VoidCallback? onSuccess;
  final void Function(String message)? onMessage;

  final formKey = GlobalKey<FormState>();

  final itemNameController =
      TextEditingController(text: 'Navy Herschel backpack');
  final brandController = TextEditingController(text: 'Herschel');
  final identifiersController =
      TextEditingController(text: 'Tan straps; red notebook inside');
  final locationController =
      TextEditingController(text: 'Central Library entrance');
  final dateController = TextEditingController(text: '08 Oct 2026');
  final timeController = TextEditingController(text: '10:00 AM');

  String selectedCategory = 'Bags';
  String selectedColor = 'Navy blue';
  bool offerReward = false;
  bool isSubmitting = false;
  XFile? selectedPhoto;

  static const List<String> categoryOptions = ['Bags', 'Electronics', 'Keys'];
  static const List<String> colorOptions = ['Navy blue', 'Black', 'Red'];

  String? requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  void setCategory(String? value) {
    if (value == null) return;
    selectedCategory = value;
    notifyListeners();
  }

  void setColor(String? value) {
    if (value == null) return;
    selectedColor = value;
    notifyListeners();
  }

  void setOfferReward(bool value) {
    offerReward = value;
    notifyListeners();
  }

  Future<void> pickImage() async {
    if (isSubmitting) return;
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        selectedPhoto = pickedFile;
        notifyListeners();
      }
    } catch (e) {
      onMessage?.call('Photo select karne mein masla hua: $e');
    }
  }

  Future<void> submitLostReport() async {
    if (isSubmitting || !formKey.currentState!.validate()) return;

    isSubmitting = true;
    notifyListeners();

    final data = <String, dynamic>{
      'itemName': itemNameController.text.trim(),
      'category': selectedCategory,
      'color': selectedColor,
      'brand': brandController.text.trim(),
      'uniqueIdentifiers': identifiersController.text.trim(),
      'lastSeenLocation': locationController.text.trim(),
      'lastSeenDate': dateController.text.trim(),
      'lastSeenTime': timeController.text.trim(),
      'offerReward': offerReward,
      'hasPhoto': selectedPhoto != null,
      'photoName': selectedPhoto?.name,
    };

    try {
      await _reportsRepository.createReport(type: 'lost', data: data);
      onMessage?.call('Lost report saved.');
      onSuccess?.call();
    } catch (e) {
      onMessage?.call('Report submit karte waqt masla aaya: $e');
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    itemNameController.dispose();
    brandController.dispose();
    identifiersController.dispose();
    locationController.dispose();
    dateController.dispose();
    timeController.dispose();
    super.dispose();
  }
}
