import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// ViewModel for step 1 of the found-item report wizard (photos).
class ReportStep1ViewModel extends ChangeNotifier {
  ReportStep1ViewModel({ImagePicker? picker, this.onMessage})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;
  final void Function(String message)? onMessage;

  static const int maxPhotos = 4;
  final List<XFile> selectedPhotos = [];

  int get photoCount => selectedPhotos.length;
  String get photoCountLabel => '$photoCount of $maxPhotos photos added';

  Map<String, dynamic> buildStepPayload() => {
        'photoCount': photoCount,
        'photoNames': selectedPhotos.map((file) => file.name).toList(),
      };

  void removePhoto(int index) {
    if (index < 0 || index >= selectedPhotos.length) return;
    selectedPhotos.removeAt(index);
    notifyListeners();
  }

  Future<void> pickImage(ImageSource source) async {
    if (selectedPhotos.length >= maxPhotos) {
      onMessage?.call('Aap maximum 4 photos hi add kar sakte hain.');
      return;
    }

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        selectedPhotos.add(pickedFile);
        notifyListeners();
      }
    } catch (e) {
      onMessage?.call('Photo select karne mein masla hua: $e');
    }
  }
}
