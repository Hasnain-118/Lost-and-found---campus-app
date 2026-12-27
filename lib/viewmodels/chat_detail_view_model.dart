import 'package:flutter/material.dart';

import '../models/chat_message.dart';

/// ViewModel for the Chat Detail screen.
class ChatDetailViewModel extends ChangeNotifier {
  final messageController = TextEditingController();
  final List<ChatMessage> messages = [
    const ChatMessage(
      text: 'Hi Ahmed! Your answers match the backpack. I\'ve kept it safe 😊',
      time: '12:32 PM',
      isMe: false,
    ),
    const ChatMessage(
      text: 'Thank you so much! Where can we meet?',
      time: '12:33 PM',
      isMe: true,
    ),
    const ChatMessage(
      text: 'I can meet you at the Library Desk at 2:30 PM.',
      time: '12:34 PM',
      isMe: false,
    ),
    const ChatMessage(
      text: 'Perfect. I\'ll bring my student ID. See you there!',
      time: '12:35 PM',
      isMe: true,
    ),
  ];

  static const String contactName = 'junaid Sarwar';
  static const String contactStatus = 'Verified student · Online';
  static const String itemTitle = 'iphone 15 pro max';
  static const String itemSubtitle = 'white phone · Claim approved';
  static const String dateLabel = 'Today · 8 October';
  static const String safetyTip =
      'Meet in a safe, public place\nUse the Library Desk or Security Office.';

  void sendMessage() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;
    messages.add(
      ChatMessage(text: text, time: 'Now', isMe: true),
    );
    messageController.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }
}
