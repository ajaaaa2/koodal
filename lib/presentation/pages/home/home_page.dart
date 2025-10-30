// presentation/pages/home/home_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_application_1/presentation/pages/post/create_post_page.dart';
import 'package:flutter_application_1/presentation/bloc/navigation/navigation_cubit.dart';

import '../../bloc/post/post_bloc.dart';
import '../../bloc/post/post_event.dart';
import '../../bloc/post/post_state.dart';

// ** 1. ADD PROFILE BLOC IMPORTS **
import 'package:flutter_application_1/presentation/bloc/profile/profile_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';

class ModernHomePage extends StatefulWidget {
  const ModernHomePage({Key? key}) : super(key: key);

  @override
  State<ModernHomePage> createState() => _ModernHomePageState();
}

class _ModernHomePageState extends State<ModernHomePage>
    with SingleTickerProviderStateMixin {
  // ... (initState, dispose, _onRefresh, _handleDoubleTapLike are all fine)
  late AnimationController _likeAnimationController;
  String? _animatingPostId;

  @override
  void initState() {
    super.initState();
    context.read<PostBloc>().add(LoadPostsEvent());
    _likeAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _likeAnimationController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    context.read<PostBloc>().add(LoadPostsEvent());
  }

  void _handleDoubleTapLike(String postId) {
    setState(() => _animatingPostId = postId);
    _likeAnimationController.forward(from: 0).then((_) {
      setState(() => _animatingPostId = null);
    });
    context.read<PostBloc>().add(LikePostEvent(postId));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Modern App Bar
          SliverAppBar(
            // ... (SliverAppBar is fine from our previous step)
            floating: true,
            backgroundColor: theme.scaffoldBackgroundColor,
            elevation: 0,
            title: ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [
                  Color.fromARGB(255, 223, 225, 231),
                  Color.fromARGB(255, 103, 101, 104),
                ],
              ).createShader(bounds),
              child: const Text(
                'Koodal',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, size: 20),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      fullscreenDialog: true,
                      builder: (context) => const ModernCreatePostPage(),
                    ),
                  );
                },
              ),
              IconButton(
                icon: Stack(
                  children: [
                    const Icon(Icons.favorite_border, size: 28),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF6B6B),
                          shape: BoxShape.circle,
                        ),
                        child: const Text(
                          '3',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                onPressed: () {
                  context.read<NavigationCubit>().navigateTo(1);
                },
              ),
              IconButton(
                icon: const Icon(Icons.send_outlined, size: 28),
                onPressed: () {
                  context.read<NavigationCubit>().navigateTo(3);
                },
              ),
              const SizedBox(width: 8),
            ],
          ),

          // Stories Section
          SliverToBoxAdapter(
            child: SizedBox(
              height: 110,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                itemCount: 10,
                itemBuilder: (context, index) {
                  // ** 2. ADD LOGIC FOR "YOUR STORY" (index 0) **
                  if (index == 0) {
                    // ** 3. WRAP "YOUR STORY" IN BLOCBUILDER **
                    return BlocBuilder<ProfileBloc, ProfileState>(
                      builder: (context, state) {
                        String name = 'Your Story';
                        String? avatarUrl =
                            'https://picsum.photos/seed/100/200/200'; // Default

                        if (state is ProfileLoaded) {
                          name = state.user.name;
                          avatarUrl = state.user.avatarUrl;
                        }

                        return _StoryItem(
                          name: name,
                          imageUrl:
                              avatarUrl ??
                              'https://picsum.photos/seed/100/200/200', // Provide fallback
                          isYourStory: true,
                          hasNewStory:
                              false, // "Your Story" never has a gradient
                        );
                      },
                    );
                  }

                  // Other user stories
                  return _StoryItem(
                    name: 'User ${index}',
                    imageUrl:
                        'https://picsum.photos/seed/${index + 100}/200/200',
                    isYourStory: false,
                    hasNewStory: index % 3 == 0,
                  );
                },
              ),
            ),
          ),

          // Posts Feed
          SliverToBoxAdapter(
            child: Container(
              height: 1,
              margin: const EdgeInsets.symmetric(vertical: 8),
              color: theme.dividerColor,
            ),
          ),

          BlocBuilder<PostBloc, PostState>(
            builder: (context, state) {
              if (state is PostsLoaded) {
                return SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final post = state.posts[index];
                    return _ModernPostCard(
                      post: post,
                      isAnimating: _animatingPostId == post.id,
                      onDoubleTap: () => _handleDoubleTapLike(post.id),
                      onLike: () =>
                          context.read<PostBloc>().add(LikePostEvent(post.id)),
                    );
                  }, childCount: state.posts.length),
                );
              }
              return const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StoryItem extends StatelessWidget {
  final String name;
  final String imageUrl;
  final bool isYourStory;
  final bool hasNewStory;

  const _StoryItem({
    required this.name,
    required this.imageUrl,
    this.isYourStory = false,
    this.hasNewStory = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: hasNewStory
                      ? const LinearGradient(
                          colors: [Color(0xFFf093fb), Color(0xFFf5576c)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  border: !hasNewStory
                      ? Border.all(color: Colors.grey.shade800, width: 2)
                      : null,
                ),
                padding: const EdgeInsets.all(3),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      width: 3,
                    ),
                    image: DecorationImage(
                      image: NetworkImage(imageUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              if (isYourStory)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C5CE7),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        width: 2,
                      ),
                    ),
                    child: const Icon(Icons.add, size: 14, color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: 70,
            child: Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: hasNewStory ? Colors.white : Colors.grey.shade600,
                fontWeight: hasNewStory ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModernPostCard extends StatelessWidget {
  final dynamic post;
  final bool isAnimating;
  final VoidCallback onDoubleTap;
  final VoidCallback onLike;

  const _ModernPostCard({
    required this.post,
    required this.isAnimating,
    required this.onDoubleTap,
    required this.onLike,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                    ),
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.scaffoldBackgroundColor,
                    ),
                    child: Center(
                      child: Text(
                        post.username[0].toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.username,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        _formatTimestamp(post.timestamp),
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_horiz),
                  onPressed: () {},
                ),
              ],
            ),
          ),

          // Post Image with Double Tap
          if (post.imageUrl != null)
            GestureDetector(
              onDoubleTap: onDoubleTap,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.network(
                    post.imageUrl!,
                    width: double.infinity,
                    height: 400,
                    fit: BoxFit.cover,
                  ),
                  if (isAnimating)
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 400),
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value * 1.5,
                          child: Opacity(
                            opacity: 1 - value,
                            child: const Icon(
                              Icons.favorite,
                              size: 100,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                _ActionButton(
                  icon: post.isLiked ? Icons.favorite : Icons.favorite_border,
                  color: post.isLiked ? const Color(0xFFFF6B6B) : null,
                  onTap: onLike,
                ),
                const SizedBox(width: 16),
                _ActionButton(icon: Icons.chat_bubble_outline, onTap: () {}),
                const SizedBox(width: 16),
                _ActionButton(icon: Icons.send_outlined, onTap: () {}),
                const Spacer(),
                _ActionButton(icon: Icons.bookmark_border, onTap: () {}),
              ],
            ),
          ),

          // Likes Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '${post.likesCount} likes',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),

          // Caption
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: RichText(
              text: TextSpan(
                style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                children: [
                  TextSpan(
                    text: '${post.username} ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: post.content),
                ],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // View Comments
          if (post.commentsCount > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'View all ${post.commentsCount} comments',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return '${difference.inDays ~/ 7}w ago';
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, size: 28, color: color),
    );
  }
}
