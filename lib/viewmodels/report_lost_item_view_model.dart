import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/cloudinary_service.dart';
import '../services/reports_repository.dart';

/// ViewModel for the Report a Lost Item screen.
///
/// Owns the form controllers, photo selection, reward switch and submission
/// through [ReportsRepository]. Snackbar/navigation are callbacks.
class ReportLostItemViewModel extends ChangeNotifier {
  ReportLostItemViewModel({
    ReportsRepository? reportsRepository,
    CloudinaryService? cloudinaryService,
    ImagePicker? picker,
    this.onSuccess,
    this.onMessage,
  })  : _reportsRepository = reportsRepository ?? FirestoreReportsRepository(),
        _cloudinaryService = cloudinaryService ?? CloudinaryService(),
        _picker = picker ?? ImagePicker();

  final ReportsRepository _reportsRepository;
  final CloudinaryService _cloudinaryService;
  final ImagePicker _picker;
  final VoidCallback? onSuccess;
  final void Function(String message)? onMessage;

  final formKey = GlobalKey<FormState>();

  final itemNameController = TextEditingController();
  final brandController = TextEditingController();
  final identifiersController = TextEditingController();
  final locationController = TextEditingController();
  final dateController = TextEditingController();
  final timeController = TextEditingController();

  String selectedCategory = 'Bags';
  String selectedColor = 'Navy blue';
  bool offerReward = false;
  bool isSubmitting = false;
  bool isUploadingImage = false;
  XFile? selectedPhoto;
  String? uploadedImageUrl;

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
    if (isSubmitting || isUploadingImage) return;
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (pickedFile != null) {
        selectedPhoto = pickedFile;
        uploadedImageUrl = null;
        notifyListeners();
      }
    } catch (e) {
      onMessage?.call('Could not select photo: $e');
    }
  }

  Future<void> submitLostReport() async {
    if (isSubmitting || !formKey.currentState!.validate()) return;

    isSubmitting = true;
    notifyListeners();

    try {
      String? imageUrl = uploadedImageUrl;
      if (selectedPhoto != null && (imageUrl == null || imageUrl.isEmpty)) {
        isUploadingImage = true;
        notifyListeners();
        imageUrl = await _cloudinaryService.uploadImage(
          image: selectedPhoto!,
          subFolder: 'lost_items',
        );
        uploadedImageUrl = imageUrl;
        isUploadingImage = false;
        notifyListeners();
      }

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
        'imageUrl': imageUrl ?? '',
      };

      await _reportsRepository.createReport(type: 'lost', data: data);
      onMessage?.call('Lost report saved.');
      onSuccess?.call();
    } catch (e) {
      onMessage?.call('Could not submit report: $e');
    } finally {
      isUploadingImage = false;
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
