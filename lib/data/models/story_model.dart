// lib/data/models/story_model.dart
import 'package:equatable/equatable.dart'; // <-- 1. ADD IMPORT

// 2. EXTEND EQUATABLE
class StoryModel extends Equatable {
  final String imageUrl;
  final Duration duration;

  // 3. MAKE CONSTRUCTOR CONST
  const StoryModel({
    required this.imageUrl,
    this.duration = const Duration(seconds: 5),
  });

  // 4. ADD PROPS
  @override
  List<Object?> get props => [imageUrl, duration];
}

// 5. EXTEND EQUATABLE
class UserStoryModel extends Equatable {
  final String userId; // <-- 1. ADD THIS FIELD
  final String username;
  final String avatarUrl;
  final List<StoryModel> stories;

  // 6. MAKE CONSTRUCTOR CONST
  const UserStoryModel({
    required this.userId, // <-- 2. ADD TO CONSTRUCTOR
    required this.username,
    required this.avatarUrl,
    required this.stories,
  });

  // 7. ADD PROPS
  @override
  List<Object?> get props => [userId, username, avatarUrl, stories]; // <-- 3. ADD TO PROPS
}