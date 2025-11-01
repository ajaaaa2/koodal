// lib/data/models/message_model.dart
class MessageModel {
  final String id;
  final String senderId;
  final String content;
  final DateTime timestamp;
  final bool isSent; // This remains a frontend-only helper

  MessageModel({
    required this.id,
    required this.senderId,
    required this.content,
    required this.timestamp,
    this.isSent = true,
  });

  // --- ADD THIS FACTORY ---
  factory MessageModel.fromJson(Map<String, dynamic> json, String currentUserId) {
    return MessageModel(
      id: json['id'].toString(),
      // Determine if the message is from "me" or "other"
      senderId: json['senderId'].toString() == currentUserId ? 'me' : 'other',
      content: json['content'],
      timestamp: DateTime.parse(json['createdAt']),
    );
  }
}