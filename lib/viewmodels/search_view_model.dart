import 'package:flutter/material.dart';

/// ViewModel for the Search screen and its filter bottom sheet.
///
/// Holds the query, recent searches and all filter selections so both the
/// screen and the modal sheet read/write the same state.
class SearchViewModel extends ChangeNotifier {
  SearchViewModel()
      : searchController = TextEditingController(text: 'Navy backpack');

  final TextEditingController searchController;
  final List<String> recentSearches = ['Navy backpack', 'Keys near Block A'];

  String selectedCategory = 'Bags';
  String selectedLocation = 'Library';
  String selectedStatus = 'Found';
  int selectedColorIndex = 0;

  static const List<String> categoryOptions = ['Bags', 'Electronics', 'All'];
  static const List<String> locationOptions = ['Library', 'Cafeteria', 'Block A'];
  static const List<String> statusOptions = ['Found', 'Lost', 'Returned'];

  static final List<Color> colorOptions = [
    const Color(0xFF2541B2),
    const Color(0xFF0F172A),
    Colors.white,
    const Color(0xFFD4B28C),
    const Color(0xFF10B981),
  ];

  String get resultButtonLabel => 'Show 12 results';

  void setCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  void setLocation(String location) {
    selectedLocation = location;
    notifyListeners();
  }

  void setStatus(String status) {
    selectedStatus = status;
    notifyListeners();
  }

  void setColorIndex(int index) {
    selectedColorIndex = index;
    notifyListeners();
  }

  void resetFilters() {
    selectedCategory = 'Bags';
    selectedStatus = 'Found';
    selectedColorIndex = 0;
    notifyListeners();
  }

  void removeRecentSearch(String term) {
    recentSearches.remove(term);
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
