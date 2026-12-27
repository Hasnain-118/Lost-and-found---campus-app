import 'package:flutter/material.dart';

/// A notification displayed in the Notifications screen.
class CampusNotification {
  const CampusNotification({
    required this.title,
    required this.description,
    required this.time,
    required this.icon,
    required this.isNew,
  });

  final String title;
  final String description;
  final String time;
  final IconData icon;
  final bool isNew;
}
