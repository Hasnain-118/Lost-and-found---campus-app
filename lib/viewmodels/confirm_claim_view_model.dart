import 'package:flutter/material.dart';

/// ViewModel for the Confirm Claim screen.
///
/// Owns the three answer controllers so claim answers live in the ViewModel.
class ConfirmClaimViewModel extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final frontPocketController =
      TextEditingController(text: '');
  final distinctiveMarkController = TextEditingController(
    text: '',
  );
  final lastLocationController =
      TextEditingController(text: '');

  static const String itemTitle = 'Selected item';
  static const String itemSubtitle = 'Found by Sara · Report F-2084';
  static const String matchLabel = 'Match';
  static const String instructions =
      'Answer the verification questions. These details will not appear publicly.';
  static const String whatHappensNext =
      'Sara reviews your answers. Once approved, chat opens so you can arrange a safe return.';

  static InputDecoration inputStyle() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E4EF)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E4EF)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF5140EB), width: 2),
      ),
    );
  }

  @override
  void dispose() {
    frontPocketController.dispose();
    distinctiveMarkController.dispose();
    lastLocationController.dispose();
    super.dispose();
  }
}
