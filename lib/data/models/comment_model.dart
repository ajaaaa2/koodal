// lib/data/models/comment_model.dart
import 'package:equatable/equatable.dart';

class CommentModel extends Equatable {
  final String id;
  final String postId;
  final String username;
  final String avatarSeed; // We'll use the username as the seed
  final String content;
  final DateTime timestamp;

  const CommentModel({
    required this.id,
    required this.postId,
    required this.username,
    required this.avatarSeed,
    required this.content,
    required this.timestamp,
  });

  // --- ADD THIS FACTORY ---
  factory CommentModel.fromJson(Map<String, dynamic> json) {
    final user = json['User'] ?? {};
    return CommentModel(
      id: json['id'].toString(),
      postId: json['postId'].toString(),
      content: json['commentText'], // Backend uses commentText
      timestamp: DateTime.parse(json['createdAt']),
      username: user['name'] ?? 'Unknown User',
      avatarSeed: user['name'] ?? 'unknown', // Use name as seed
    );
  }

  @override
  List<Object?> get props =>
      [id, postId, username, avatarSeed, content, timestamp];
}