import 'package:flutter/material.dart';

import '../models/chat_conversation.dart';

/// ViewModel for the legacy Chats screen (`screens/chat/chat_screen.dart`).
class ChatListViewModel extends ChangeNotifier {
  final searchController = TextEditingController();

  static const String subtitle = 'Good conversations. Happy returns.';
  static const String safetyTitle = 'Keep conversations on campus';
  static const String safetySubtitle =
      'Never share passwords, payment details, or verification codes.';

  int selectedFilterIndex = 0;
  static const List<String> filterLabels = ['All messages', 'Unread · 2'];

  static const List<ChatConversation> conversations = [
    ChatConversation(
      name: 'Junaid Sarwar',
      initials: 'JS',
      item: 'iphone 15 pro max',
      message: 'I can meet you at the Library Desk.',
      time: '2m',
      unread: 2,
      imageAsset: 'assets/images/phone.png',
    ),
    ChatConversation(
      name: 'Hasnain',
      initials: 'H',
      item: 'Keys with teal keyring',
      message: 'Thanks, I\'ll check with security.',
      time: '1h',
      unread: 1,
      imageAsset: 'assets/images/wallet.png',
    ),
    ChatConversation(
      name: 'Minahil Rani',
      initials: 'MR',
      item: 'Silver laptop',
      message: 'Glad we found the owner!',
      time: 'Tue',
      unread: 0,
      imageAsset: 'assets/images/phone.png',
    ),
    ChatConversation(
      name: 'Campus Security',
      initials: 'CS',
      item: 'University ID card',
      message: 'Collected from the desk. Thank you.',
      time: 'Mon',
      unread: 0,
      imageAsset: 'assets/images/bottle.png',
    ),
  ];

  List<ChatConversation> get visibleConversations {
    final query = searchController.text.trim().toLowerCase();
    var result = conversations;
    if (selectedFilterIndex == 1) {
      result = result.where((chat) => chat.hasUnread).toList();
    }
    if (query.isNotEmpty) {
      result = result
          .where((chat) => chat.name.toLowerCase().contains(query))
          .toList();
    }
    return result;
  }

  void selectFilter(int index) {
    if (index < 0 || index >= filterLabels.length) return;
    selectedFilterIndex = index;
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
