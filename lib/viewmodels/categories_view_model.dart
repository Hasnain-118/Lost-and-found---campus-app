import 'package:flutter/material.dart';

import '../models/category_entry.dart';

/// ViewModel for the Browse Categories screen.
class CategoriesViewModel {
  final List<CategoryEntry> categories = const [
    CategoryEntry(name: 'Electronics', itemCountLabel: '', icon: Icons.laptop_outlined),
    CategoryEntry(name: 'Bags', itemCountLabel: '', icon: Icons.backpack_outlined),
    CategoryEntry(name: 'Wallets', itemCountLabel: '', icon: Icons.account_balance_wallet_outlined),
    CategoryEntry(name: 'Keys', itemCountLabel: '', icon: Icons.vpn_key_outlined),
    CategoryEntry(name: 'ID / Cards', itemCountLabel: '', icon: Icons.badge_outlined),
    CategoryEntry(name: 'Books', itemCountLabel: '', icon: Icons.menu_book_outlined),
    CategoryEntry(name: 'Clothing', itemCountLabel: '', icon: Icons.checkroom_outlined),
    CategoryEntry(name: 'Accessories', itemCountLabel: '', icon: Icons.watch_outlined),
    CategoryEntry(name: 'Others', itemCountLabel: '', icon: Icons.category_outlined),
  ];

  final String tipTitle = 'Not sure where it belongs?';
  final String tipSubtitle = 'Try searching a color, brand, or campus location.';
}
