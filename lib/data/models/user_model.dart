// lib/data/models/user_model.dart
import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String name;
  final String username;
  final String? bio;
  final String? avatarUrl; // App uses avatarUrl
  final List<String> interests;
  final int postsCount;
  final int followersCount;
  final int followingCount;
  final bool isFollowing;

  const UserModel({
    required this.id,
    required this.name,
    required this.username,
    this.bio,
    this.avatarUrl,
    this.interests = const [],
    this.postsCount = 0, // Server doesn't send this, we'll use 0 for now
    this.followersCount = 0, // Server doesn't send this
    this.followingCount = 0, // Server doesn't send this
    this.isFollowing = false, // We will control this on the client
  });

  // --- ADD THIS FACTORY CONSTRUCTOR ---
  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Helper to parse interests which are stored as JSON in your DB
    List<String> parseInterests(dynamic interestsJson) {
      if (interestsJson is List) {
        return interestsJson.map((item) => item.toString()).toList();
      }
      return [];
    }

    return UserModel(
      id: json['id'].toString(),
      name: json['name'] ?? 'No Name',
      // Your backend doesn't have 'username', so we'll use email or name
      username: json['email'] ?? json['name'], 
      bio: json['bio'],
      avatarUrl: json['profilePic'], // Map 'profilePic' to 'avatarUrl'
      interests: parseInterests(json['interests']),
      // Note: Your backend /api/users/:id doesn't return post/follower counts.
      // We will add this logic later. For now, we'll use defaults.
    );
  }
  // --- END OF ADDITION ---


  @override
  List<Object?> get props => [
        id,
        name,
        username,
        bio,
        avatarUrl,
        interests,
        postsCount,
        followersCount,
        followingCount,
        isFollowing,
      ];

  UserModel copyWith({
    String? id,
    String? name,
    String? username,
    String? bio,
    String? avatarUrl,
    List<String>? interests,
    int? postsCount,
    int? followersCount,
    int? followingCount,
    bool? isFollowing,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      interests: interests ?? this.interests,
      postsCount: postsCount ?? this.postsCount,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }
}