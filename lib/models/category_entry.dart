import 'package:flutter/material.dart';

/// One tile on the Browse Categories screen.
class CategoryEntry {
  const CategoryEntry({
    required this.name,
    required this.itemCountLabel,
    required this.icon,
  });

  final String name;
  final String itemCountLabel;
  final IconData icon;
}
