import 'package:flutter/foundation.dart';

import '../models/campus_item.dart';
import '../services/auth_repository.dart';
import '../services/campus_feed_repository.dart';

/// ViewModel for the Home screen.
///
/// Owns the greeting, category chips, default cards and live Firestore streams
/// for recently found and lost items. All Firebase/data mapping lives here;
/// the View only renders [CampusItem]s and forwards navigation.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    AuthRepository? authRepository,
    CampusFeedRepository? feedRepository,
  })  : _authRepository = authRepository ?? FirebaseAuthRepository(),
        _feedRepository = feedRepository ?? FirestoreCampusFeedRepository();

  final AuthRepository _authRepository;
  final CampusFeedRepository _feedRepository;

  static const List<String> categories = [
    'All items',
    'Bags',
    'Electronics',
    'Keys',
  ];

  int _selectedCategoryIndex = 0;
  int get selectedCategoryIndex => _selectedCategoryIndex;
  String get selectedCategory => categories[_selectedCategoryIndex];

  static const List<CampusItem> defaultFoundCards = [
    CampusItem(
      id: 'default-iphone',
      title: 'iPhone 14',
      subtitle: 'Cafeteria · 10m',
      status: 'Found',
      category: 'Electronics',
      imageAsset: 'assets/images/phone.png',
    ),
    CampusItem(
      id: 'default-wallet',
      title: 'Leather wallet',
      subtitle: 'Block A · 35m',
      status: 'Found',
      category: 'Keys',
      imageAsset: 'assets/images/wallet.png',
    ),
  ];

  static const CampusItem defaultMatchCard = CampusItem(
    id: 'default-match',
    title: 'Navy Herschel backpack',
    subtitle: 'Your navy backpack · Central Library',
    status: 'Found',
    category: 'Bags',
    imageAsset: 'assets/images/backpack.png',
  );

  String get greetingName => _authRepository.greetingName;

  Stream<List<CampusItem>> get foundItemsStream =>
      _feedRepository.watchRecentFoundItems(limit: 4);

  Stream<List<CampusItem>> get lostItemsStream =>
      _feedRepository.watchRecentLostItems(limit: 1);

  void selectCategory(int index) {
    if (index < 0 || index >= categories.length) return;
    _selectedCategoryIndex = index;
    notifyListeners();
  }

  List<CampusItem> visibleFoundCards(List<CampusItem> liveItems) {
    final combined = <CampusItem>[...liveItems, ...defaultFoundCards];
    if (_selectedCategoryIndex == 0) {
      return combined.take(2).toList();
    }
    final selected = selectedCategory.toLowerCase();
    final filtered = combined
        .where((item) => item.category.toLowerCase() == selected)
        .toList();
    final display = filtered.isEmpty ? combined : filtered;
    return display.take(2).toList();
  }

  CampusItem resolveMatchCard(List<CampusItem> latestLostItems) {
    if (latestLostItems.isEmpty) return defaultMatchCard;
    return latestLostItems.first;
  }
}
