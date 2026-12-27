import 'package:flutter/material.dart';

/// ViewModel for the Item Returned screen.
class ItemReturnedViewModel extends ChangeNotifier {
  final thankYouController =
      TextEditingController(text: 'Thank you for keeping my bag safe, Sara!');

  int _rating = 5;
  int get rating => _rating;

  static const String recipientName = 'junaid Sarwar';
  static const String recipientInitials = 'SK';
  static const String returnedItemLabel = 'Returned · iphone 15 pro max';
  static const String returnedAt = 'Returned at Library Desk · 8 Oct, 2:35 PM';

  String get ratingLabel => '$_rating out of 5 · Wonderful!';

  void setRating(int value) {
    if (value < 1 || value > 5) return;
    _rating = value;
    notifyListeners();
  }

  @override
  void dispose() {
    thankYouController.dispose();
    super.dispose();
  }
}
