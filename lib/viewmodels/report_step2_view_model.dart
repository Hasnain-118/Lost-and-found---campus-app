import 'package:flutter/material.dart';

/// ViewModel for step 2 of the found-item report wizard (item details).
class ReportStep2ViewModel extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();

  final itemNameController = TextEditingController();
  final brandController = TextEditingController();
  final descriptionController = TextEditingController();
  final dateFoundController = TextEditingController();
  final timeFoundController = TextEditingController();
  final secretDetailController = TextEditingController();

  String selectedCategory = 'Bags';
  String selectedColor = 'Navy blue';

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

  /// Merges collected details into route arguments and returns `null` if
  /// validation fails.
  Map<String, dynamic>? buildPayload(Map<String, dynamic> existingArgs) {
    if (!formKey.currentState!.validate()) return null;

    return <String, dynamic>{
      ...existingArgs,
      'itemName': itemNameController.text.trim(),
      'category': selectedCategory,
      'color': selectedColor,
      'brand': brandController.text.trim(),
      'description': descriptionController.text.trim(),
      'dateFound': dateFoundController.text.trim(),
      'timeFound': timeFoundController.text.trim(),
      'secretDetail': secretDetailController.text.trim(),
    };
  }

  @override
  void dispose() {
    itemNameController.dispose();
    brandController.dispose();
    descriptionController.dispose();
    dateFoundController.dispose();
    timeFoundController.dispose();
    secretDetailController.dispose();
    super.dispose();
  }
}
