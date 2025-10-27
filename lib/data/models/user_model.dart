class UserModel {
  final String id;
  final String name;
  final String username;
  final String? bio;
  final String? profileImage;
  final List<String> interests;
  final int postsCount;
  final int followersCount;
  final int followingCount;

  UserModel({
    required this.id,
    required this.name,
    required this.username,
    this.bio,
    this.profileImage,
    this.interests = const [],
    this.postsCount = 0,
    this.followersCount = 0,
    this.followingCount = 0, required String avatarUrl,
  });

  String? get avatarUrl => null;

  copyWith({required String avatarUrl}) {}
}
