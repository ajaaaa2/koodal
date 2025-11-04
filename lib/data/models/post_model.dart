// lib/data/models/post_model.dart
import 'package:equatable/equatable.dart';

class PostModel extends Equatable {
  final String id;
  final String userId;
  final String username;
  final String? userAvatar;
  final String content;
  final String? imageUrl;
  final DateTime timestamp;
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final bool isLiked;
  // We don't need the full comment list here,
  // the BLoC and PostDetailPage handle that separately.

  const PostModel({
    required this.id,
    required this.userId,
    required this.username,
    this.userAvatar,
    required this.content,
    this.imageUrl,
    required this.timestamp,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.sharesCount = 0,
    this.isLiked = false,
  });

  // --- ADD THIS FACTORY ---
  factory PostModel.fromJson(Map<String, dynamic> json) {
    final user = json['User'] ?? {};
    final comments = json['Comments'] as List? ?? [];
    
    return PostModel(
      id: json['id'].toString(),
      userId: json['userId'].toString(),
      content: json['content'],
      imageUrl: json['mediaUrl'], // Backend uses mediaUrl
      timestamp: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      likesCount: json['likes'] ?? 0,
      commentsCount: comments.length, // Get count from the included array
      username: user['name'] ?? 'Unknown User',
      userAvatar: user['profilePic'], // Backend uses profilePic
      isLiked: false, // Backend doesn't track this per user, so default to false
    );
  }
  // --- END OF FACTORY ---

  PostModel copyWith({
    String? id,
    String? userId,
    String? username,
    String? userAvatar,
    String? content,
    String? imageUrl,
    DateTime? timestamp,
    int? likesCount,
    int? commentsCount,
    int? sharesCount,
    bool? isLiked,
  }) {
    return PostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userAvatar: userAvatar ?? this.userAvatar,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      timestamp: timestamp ?? this.timestamp,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      isLiked: isLiked ?? this.isLiked,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        username,
        userAvatar,
        content,
        imageUrl,
        likesCount,
        commentsCount,
        sharesCount,
        isLiked,
      ];
}