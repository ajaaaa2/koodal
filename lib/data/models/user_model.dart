import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String name;
  final String username;
  final String? bio;
  final String? avatarUrl;
  final List<String> interests;
  final int postsCount;
  final int followersCount;
  final int followingCount;

  const UserModel({
    required this.id,
    required this.name,
    required this.username,
    this.bio,
    this.avatarUrl,
    this.interests = const [],
    this.postsCount = 0,
    this.followersCount = 0,
    this.followingCount = 0,
  });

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
  ];

  // ** THIS IS THE CORRECT copyWith METHOD **
  // Notice there are NO 'required' keywords here.
  // All parameters are optional and nullable (e.g., String?, int?)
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
    );
  }
}
