import 'package:flutter/material.dart';

/// ViewModel for the Plan a Safe Return screen.
class PlanReturnViewModel extends ChangeNotifier {
  final dateController = TextEditingController(text: '08 Oct 2026');
  final timeController = TextEditingController(text: '2:30 PM');

  static const String itemTitle = 'iphone 15 promax';
  static const String itemSubtitle = 'Meeting Junaid · Verified claim';

  static const List<String> meetupPoints = ['Library Desk ✓', 'Security Office'];
  int selectedMeetupIndex = 0;

  static const String confirmationCode = 'LF-1084 · one-time code';
  static const String qrSubtitle =
      'Show this to Junaid after receiving your item. The finder scans it to confirm the return.';
  static const String idTitle = 'Bring your university ID';
  static const String idSubtitle =
      'Meet during campus hours and check the item before confirming.';

  String get selectedMeetup => meetupPoints[selectedMeetupIndex];

  void selectMeetup(int index) {
    if (index < 0 || index >= meetupPoints.length) return;
    selectedMeetupIndex = index;
    notifyListeners();
  }

  @override
  void dispose() {
    dateController.dispose();
    timeController.dispose();
    super.dispose();
  }
}
