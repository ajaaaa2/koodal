class ChatModel {
  final String id;
  final String name;
  final String? lastMessage;
  final DateTime? timestamp;
  final String? avatarUrl;
  final bool isOnline;
  final int unreadCount;
  final bool isMuted;

  ChatModel({
    required this.id,
    required this.name,
    this.lastMessage,
    this.timestamp,
    this.avatarUrl,
    this.isOnline = false,
    this.unreadCount = 0,
    this.isMuted = false,
  });
}