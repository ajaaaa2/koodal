// lib/data/models/chat_model.dart
class ChatModel {
  final String id; // This will be the *other user's* ID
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

  // --- ADD THIS FACTORY ---
  factory ChatModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] ?? {};
    final lastMessage = json['lastMessage'] ?? {};

    return ChatModel(
      id: user['id'].toString(), // The ID of the chat is the other user's ID
      name: user['name'] ?? 'Unknown',
      avatarUrl: user['profilePic'], // Backend uses profilePic
      lastMessage: lastMessage['content'],
      timestamp: lastMessage['createdAt'] != null
          ? DateTime.tryParse(json['date'] ?? '') ?? DateTime.now()
          : null,
      isOnline: false, // Socket.io will manage this
      unreadCount: 0,  // Logic for this would be custom
      isMuted: false,  // Logic for this would be custom
    );
  }
  // --- END OF FACTORY ---
}