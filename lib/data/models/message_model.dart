// lib/data/models/message_model.dart
class MessageModel {
  final String id;
  final String senderId;
  final String content;
  final DateTime timestamp;
  final bool isSent;
  final String? clientMsgId; // <-- 1. ADD THIS FIELD

  MessageModel({
    required this.id,
    required this.senderId,
    required this.content,
    required this.timestamp,
    this.isSent = true,
    this.clientMsgId, // <-- 2. ADD THIS TO THE CONSTRUCTOR
  });

  // --- ADD THIS FACTORY ---
  factory MessageModel.fromJson(Map<String, dynamic> json, String currentUserId) {
    return MessageModel(
      id: json['id'].toString(),
      // Determine if the message is from "me" or "other"
      senderId: json['senderId'].toString() == currentUserId ? 'me' : 'other',
      content: json['content'],
      timestamp: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      // --- 3. ADD clientMsgId from the JSON (requires backend change) ---
      clientMsgId: json['clientMsgId'], 
    );
  }

  // --- 4. ADD copyWith (if you don't have it) ---
  MessageModel copyWith({
    String? id,
    String? senderId,
    String? content,
    DateTime? timestamp,
    bool? isSent,
    String? clientMsgId,
  }) {
    return MessageModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      isSent: isSent ?? this.isSent,
      clientMsgId: clientMsgId ?? this.clientMsgId,
    );
  }
} 