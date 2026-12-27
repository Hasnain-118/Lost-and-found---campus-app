/// A conversation preview shown in the Chats screen.
class ChatConversation {
  const ChatConversation({
    required this.name,
    required this.initials,
    required this.item,
    required this.message,
    required this.time,
    required this.unread,
    required this.imageAsset,
  });

  final String name;
  final String initials;
  final String item;
  final String message;
  final String time;
  final int unread;
  final String imageAsset;

  bool get hasUnread => unread > 0;
}
