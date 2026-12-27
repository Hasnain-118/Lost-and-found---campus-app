import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

/// Cloudinary unsigned upload service.
///
/// Uses the preset configured for this project. No API secret/key is stored
/// in the app.
class CloudinaryService {
  CloudinaryService({http.Client? client, ImagePicker? picker})
      : _client = client ?? http.Client(),
        _picker = picker ?? ImagePicker();

  static const String _cloudName = 'qtvyz3lk';
  static const String _uploadPreset = 'lost_found_flutter_upload';
  static const String _rootFolder = 'campus_app';

  final http.Client _client;
  final ImagePicker _picker;

  Uri get _uploadUri =>
      Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/image/upload');

  /// Uploads [image] to Cloudinary under `campus_app/<subFolder>`.
  ///
  /// Returns the uploaded image's `secure_url`.
  /// Throws a [CloudinaryUploadException] with a clear message on failure.
  Future<String> uploadImage({
    required XFile image,
    required String subFolder,
  }) async {
    final sanitizedSubFolder = _sanitizeSubFolder(subFolder);
    final folder = '$_rootFolder/$sanitizedSubFolder';

    final request = http.MultipartRequest('POST', _uploadUri)
      ..fields['upload_preset'] = _uploadPreset
      ..fields['folder'] = folder;

    try {
      final bytes = await image.readAsBytes();
      if (bytes.isEmpty) {
        throw const CloudinaryUploadException('Selected image is empty.');
      }

      final filename = image.name.trim().isEmpty ? 'upload.jpg' : image.name.trim();

      // Web: blob/path is not a real filesystem path, so use bytes.
      // Mobile/desktop: bytes also work and avoids dart:io path handling.
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: filename,
        ),
      );
    } on CloudinaryUploadException {
      rethrow;
    } catch (e) {
      throw CloudinaryUploadException('Could not read selected image: $e');
    }

    http.StreamedResponse streamed;
    try {
      streamed = await _client.send(request).timeout(const Duration(seconds: 45));
    } catch (e) {
      final message = e.toString();
      if (message.contains('SocketException') || message.contains('ClientException')) {
        throw const CloudinaryUploadException(
          'No internet connection. Please check your network and try again.',
        );
      }
      if (message.contains('TimeoutException')) {
        throw const CloudinaryUploadException(
          'Image upload timed out. Please try again.',
        );
      }
      throw CloudinaryUploadException('Could not upload image: $e');
    }

    final responseBody = await streamed.stream.bytesToString();
    Map<String, dynamic> payload = const <String, dynamic>{};
    if (responseBody.isNotEmpty) {
      try {
        final decoded = jsonDecode(responseBody);
        if (decoded is Map<String, dynamic>) {
          payload = decoded;
        } else if (decoded is Map) {
          payload = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        // Keep payload empty; handled below using status code.
      }
    }

    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      final serverMessage = _extractErrorMessage(payload);
      throw CloudinaryUploadException(
        serverMessage ??
            'Image upload failed (HTTP ${streamed.statusCode}). Please try again.',
      );
    }

    final secureUrl = (payload['secure_url'] ?? '').toString().trim();
    if (secureUrl.isEmpty) {
      throw const CloudinaryUploadException(
        'Image upload succeeded but no secure URL was returned.',
      );
    }

    if (kDebugMode) {
      // Debug-only confirmation without exposing secrets.
      debugPrint('Cloudinary upload OK ($sanitizedSubFolder): $secureUrl');
    }

    return secureUrl;
  }

  /// Picks an image and uploads it to Cloudinary.
  ///
  /// Returns the secure URL, or `null` if the user cancelled picking.
  Future<String?> pickAndUpload({
    required String subFolder,
    ImageSource source = ImageSource.gallery,
  }) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (picked == null) return null;
    return uploadImage(image: picked, subFolder: subFolder);
  }

  String _sanitizeSubFolder(String subFolder) {
    var value = subFolder.trim().replaceAll('\\', '/');
    // Prevent accidental "campus_app/campus_app/..." duplication.
    while (value.startsWith('campus_app/')) {
      value = value.substring('campus_app/'.length);
    }
    value = value.replaceAll(RegExp(r'^/+|/+$'), '');
    if (value.isEmpty) return 'other_uploads';
    return value;
  }

  String? _extractErrorMessage(Map<String, dynamic> payload) {
    final error = payload['error'];
    if (error is Map) {
      final message = (error['message'] ?? '').toString().trim();
      if (message.isNotEmpty) return message;
    }
    final message = (payload['message'] ?? '').toString().trim();
    if (message.isNotEmpty) return message;
    return null;
  }
}

class CloudinaryUploadException implements Exception {
  const CloudinaryUploadException(this.message);
  final String message;

  @override
  String toString() => message;
}
