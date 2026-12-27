import 'package:flutter/foundation.dart';

import '../models/campus_item.dart';

/// ViewModel for the Around Campus browse screen.
class AroundCampusViewModel extends ChangeNotifier {
  int selectedFilterIndex = 0;

  static const List<String> filters = [
    'Found · 48',
    'Lost · 32',
    'Newest first',
  ];

  static const List<CampusItem> items = [
    CampusItem(
      id: 'around-backpack',
      title: 'Navy Herschel backpack',
      subtitle: 'Central Library · Today, 10:20 AM',
      status: 'Found',
      category: 'Bags',
      imageAsset: 'assets/images/backpack.png',
    ),
    CampusItem(
      id: 'around-bottle',
      title: 'Sage insulated bottle',
      subtitle: 'Sports Complex · Today, 9:45 AM',
      status: 'Found',
      category: 'Others',
      imageAsset: 'assets/images/bottle.png',
    ),
  ];

  void selectFilter(int index) {
    if (index < 0 || index >= filters.length) return;
    selectedFilterIndex = index;
    notifyListeners();
  }
}
