import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../services/cloudinary_service.dart';

/// ViewModel for step 1 of the found-item report wizard (photos).
class ReportStep1ViewModel extends ChangeNotifier {
  ReportStep1ViewModel({ImagePicker? picker, CloudinaryService? cloudinaryService, this.onMessage})
      : _picker = picker ?? ImagePicker(),
        _cloudinaryService = cloudinaryService ?? CloudinaryService();

  final ImagePicker _picker;
  final CloudinaryService _cloudinaryService;
  final void Function(String message)? onMessage;

  static const int maxPhotos = 4;
  final List<XFile> selectedPhotos = [];
  bool isUploading = false;

  int get photoCount => selectedPhotos.length;
  String get photoCountLabel => '$photoCount of $maxPhotos photos added';

  Map<String, dynamic> buildStepPayload({String? imageUrl, List<String>? imageUrls}) => {
        'photoCount': photoCount,
        'photoNames': selectedPhotos.map((file) => file.name).toList(),
        'imageUrl': imageUrl ?? '',
        'imageUrls': imageUrls ?? <String>[],
      };

  void removePhoto(int index) {
    if (index < 0 || index >= selectedPhotos.length) return;
    selectedPhotos.removeAt(index);
    notifyListeners();
  }

  Future<void> pickImage(ImageSource source) async {
    if (selectedPhotos.length >= maxPhotos) {
      onMessage?.call('You can add up to 4 photos.');
      return;
    }

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (pickedFile != null) {
        selectedPhotos.add(pickedFile);
        notifyListeners();
      }
    } catch (e) {
      onMessage?.call('Could not select photo: $e');
    }
  }

  Future<Map<String, dynamic>?> uploadAndBuildPayload() async {
    if (isUploading) return null;
    if (selectedPhotos.isEmpty) {
      return buildStepPayload();
    }
    isUploading = true;
    notifyListeners();
    try {
      final urls = <String>[];
      for (final photo in selectedPhotos) {
        final url = await _cloudinaryService.uploadImage(
          image: photo,
          subFolder: 'found_items',
        );
        urls.add(url);
      }
      return buildStepPayload(imageUrl: urls.first, imageUrls: urls);
    } catch (e) {
      onMessage?.call('Could not upload photo: $e');
      return null;
    } finally {
      isUploading = false;
      notifyListeners();
    }
  }
}
