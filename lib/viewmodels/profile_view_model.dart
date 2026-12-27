import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../models/report_item.dart';
import '../services/auth_repository.dart';
import '../services/cloudinary_service.dart';
import '../services/reports_repository.dart';

/// ViewModel for the Profile screen.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    AuthRepository? authRepository,
    ReportsRepository? reportsRepository,
    CloudinaryService? cloudinaryService,
  })  : _authRepository = authRepository ?? FirebaseAuthRepository(),
        _reportsRepository = reportsRepository ?? FirestoreReportsRepository(),
        _cloudinaryService = cloudinaryService ?? CloudinaryService();

  final AuthRepository _authRepository;
  final ReportsRepository _reportsRepository;
  final CloudinaryService _cloudinaryService;

  bool isUploadingPhoto = false;
  int _selectedFilterIndex = 0;
  int get selectedFilterIndex => _selectedFilterIndex;

  Stream<Map<String, dynamic>?> get profileStream => _authRepository.watchCurrentUserProfile();
  Stream<List<ReportItem>> get reportsStream => _reportsRepository.watchReports();

  void selectFilter(int index) {
    if (index < 0 || index > 2) return;
    _selectedFilterIndex = index;
    notifyListeners();
  }

  List<ReportItem> filteredReports(List<ReportItem> all) {
    switch (_selectedFilterIndex) {
      case 0:
        return all.where((r) => r.isLost && !r.isReturned).toList();
      case 1:
        return all.where((r) => !r.isLost && !r.isReturned).toList();
      default:
        return all.where((r) => r.isReturned).toList();
    }
  }

  int countLost(List<ReportItem> all) => all.where((r) => r.isLost && !r.isReturned).length;
  int countFound(List<ReportItem> all) => all.where((r) => !r.isLost && !r.isReturned).length;
  int countReturned(List<ReportItem> all) => all.where((r) => r.isReturned).length;

  String get greetingName => _authRepository.greetingName;
  String? get email => _authRepository.currentUserEmail;

  Future<String?> pickAndUploadProfileImage() async {
    if (isUploadingPhoto) return null;
    isUploadingPhoto = true;
    notifyListeners();
    try {
      final url = await _cloudinaryService.pickAndUpload(
        subFolder: 'profile_pictures',
        source: ImageSource.gallery,
      );
      if (url == null) return null;
      await _authRepository.updateProfileImage(url);
      return url;
    } finally {
      isUploadingPhoto = false;
      notifyListeners();
    }
  }
}
