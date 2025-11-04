// lib/data/models/notification_model.dart
import 'package:flutter_application_1/data/models/user_model.dart'; // We can use UserModel for the sender

// --- 1. UPDATE THE ENUM TO MATCH THE BACKEND ---
enum NotificationType { follow, like, comment, event_join, unknown, mention }

class NotificationModel {
  final String id;
  final NotificationType type;
  final String username;
  final String avatarSeed; // This will now be a URL or a seed
  final String content;
  final String? postPreviewSeed; // We'll keep this for UI, but backend doesn't send it
  final DateTime timestamp;

  NotificationModel({
    required this.id,
    required this.type,
    required this.username,
    required this.avatarSeed,
    required this.content,
    this.postPreviewSeed,
    required this.timestamp,
  });

  // --- 2. ADD THIS FROMJSON FACTORY ---
  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    // Parse the sender object
    final sender = json['sender'];
    String username = 'Unknown User';
    String avatarSeed = 'default';

    if (sender != null) {
      username = sender['name'] ?? 'Unknown User';
      // Use profilePic if available, otherwise fall back to name as a seed
      avatarSeed = sender['profilePic'] ?? sender['name'] ?? 'default';
    }

    // Convert backend string type to enum
    NotificationType type;
    switch (json['type']) {
      case 'follow':
        type = NotificationType.follow;
        break;
      case 'like':
        type = NotificationType.like;
        break;
      case 'comment':
        type = NotificationType.comment;
        break;
      case 'event_join':
        type = NotificationType.event_join;
        break;
      default:
        type = NotificationType.unknown;
    }

    // TODO: The backend doesn't send a post preview image URL.
    // For "like" and "comment" types, you would ideally fetch
    // the post specified by `targetId: json['targetId']`
    // to get its `mediaUrl`.
    // For now, we'll just use a mock seed.
    String? postPreviewSeed;
    if (type == NotificationType.like || type == NotificationType.comment) {
      postPreviewSeed = json['targetId']?.toString() ?? 'post_preview';
    }

    return NotificationModel(
      id: json['id'].toString(),
      type: type,
      username: username,
      avatarSeed: avatarSeed,
      content: json['content'],
      timestamp:DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      postPreviewSeed: postPreviewSeed,
    );
  }
}