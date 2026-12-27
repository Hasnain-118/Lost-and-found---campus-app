import 'package:flutter/material.dart';

import '../models/campus_notification.dart';

/// ViewModel for the Notifications screen.
class NotificationsViewModel extends ChangeNotifier {
  final String sectionLabel = 'TODAY';

  final List<CampusNotification> todayNotifications = const [
    CampusNotification(
      title: 'New match found · 94%',
      description: 'A navy backpack was found at Central Library.',
      time: '12:15 PM · 8 Oct',
      icon: Icons.auto_awesome,
      isNew: true,
    ),
    CampusNotification(
      title: 'New message from Sara',
      description: '"I can meet you at the Library Desk."',
      time: '12:34 PM · 8 Oct',
      icon: Icons.chat_bubble_outline,
      isNew: true,
    ),
  ];

  int get unreadCount => todayNotifications.where((n) => n.isNew).length;
}
