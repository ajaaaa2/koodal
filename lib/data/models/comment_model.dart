// lib/data/models/comment_model.dart
import 'package:equatable/equatable.dart';

class CommentModel extends Equatable {
  final String id;
  final String postId;
  final String username;
  // --- 1. CHANGE THIS ---
  final String? avatarUrl; // Was avatarSeed
  final String content;
  final DateTime timestamp;

  const CommentModel({
    required this.id,
    required this.postId,
    required this.username,
    // --- 2. UPDATE CONSTRUCTOR ---
    this.avatarUrl, // Was required this.avatarSeed
    required this.content,
    required this.timestamp,
  });

  // --- 3. UPDATE FACTORY ---
  factory CommentModel.fromJson(Map<String, dynamic> json) {
    final user = json['User'] ?? {};
    return CommentModel(
      id: json['id'].toString(),
      postId: json['postId'].toString(),
      content: json['commentText'], // Backend uses commentText
      timestamp: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      username: user['name'] ?? 'Unknown User',
      avatarUrl: user['profilePic'], // <-- GET THE REAL URL
    );
  }

  @override
  // --- 4. UPDATE PROPS ---
  List<Object?> get props =>
      [id, postId, username, avatarUrl, content, timestamp];
}