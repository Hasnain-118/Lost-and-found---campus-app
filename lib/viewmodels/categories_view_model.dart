import 'package:flutter/material.dart';

import '../models/category_entry.dart';

/// ViewModel for the Browse Categories screen.
class CategoriesViewModel extends ChangeNotifier {
  final List<CategoryEntry> categories = const [
    CategoryEntry(
      name: 'Electronics',
      itemCountLabel: '24 items',
      icon: Icons.laptop_outlined,
    ),
    CategoryEntry(
      name: 'Bags',
      itemCountLabel: '12 items',
      icon: Icons.backpack_outlined,
    ),
    CategoryEntry(
      name: 'Wallets',
      itemCountLabel: '8 items',
      icon: Icons.account_balance_wallet_outlined,
    ),
    CategoryEntry(
      name: 'Keys',
      itemCountLabel: '17 items',
      icon: Icons.vpn_key_outlined,
    ),
    CategoryEntry(
      name: 'ID / Cards',
      itemCountLabel: '9 items',
      icon: Icons.badge_outlined,
    ),
    CategoryEntry(
      name: 'Books',
      itemCountLabel: '14 items',
      icon: Icons.menu_book_outlined,
    ),
    CategoryEntry(
      name: 'Clothing',
      itemCountLabel: '6 items',
      icon: Icons.checkroom_outlined,
    ),
    CategoryEntry(
      name: 'Accessories',
      itemCountLabel: '11 items',
      icon: Icons.watch_outlined,
    ),
    CategoryEntry(
      name: 'Others',
      itemCountLabel: '5 items',
      icon: Icons.category_outlined,
    ),
  ];

  final String tipTitle = 'Not sure where it belongs?';
  final String tipSubtitle =
      'Try searching a color, brand, or campus location.';
}
