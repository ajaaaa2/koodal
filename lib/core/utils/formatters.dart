// lib/core/utils/formatters.dart
import 'package:intl/intl.dart';

class Formatters {
  // For Posts (e.g., "3h ago", "2d ago")
  static String formatPostTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return '${difference.inDays ~/ 7}w ago';
  }

  // For Notifications (e.g., "3h", "2d")
  static String formatNotificationTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes}m';
    if (difference.inHours < 24) return '${difference.inHours}h';
    return '${difference.inDays}d';
  }

  // For Chat Lists (e.g., "10:30 PM", "Yesterday", "Mon")
  static String formatChatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (now.day == timestamp.day) {
      // Today: Show time
      return DateFormat.jm().format(timestamp);
    } else if (difference.inDays == 1) {
      // Yesterday
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      // This week: Show day name
      return DateFormat.E().format(timestamp); // e.g., "Mon"
    }
    // Older: Show date
    return DateFormat('dd/MM/yy').format(timestamp);
  }
}