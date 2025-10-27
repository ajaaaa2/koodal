import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_event.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/post/post_bloc.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<PostBloc>().add(LoadPostsEvent());
  }

  Future<void> _onRefresh() async {
    context.read<PostBloc>().add(LoadPostsEvent());
  }

  @override
  Widget build(BuildContext context) {
    // Get theme data
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        // Use theme styles
        title: Text('Companio', style: textTheme.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: CircleAvatar(
              radius: 18,
              // Use theme color
              backgroundColor: theme.colorScheme.primary,
              child: Text(
                'A',
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Stories section
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 6,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.colorScheme.primary,
                            width: 2,
                          ),
                        ),
                        child: CircleAvatar(
                          // Use theme color
                          backgroundColor: theme.colorScheme.surface,
                          child: Text(
                            String.fromCharCode(65 + index),
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        index == 0 ? 'You' : 'User ${index + 1}',
                        // Use theme style
                        style: textTheme.labelSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          Divider(height: 1, color: theme.dividerColor),

          // Posts
          Expanded(
            // Add Pull-to-Refresh
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: BlocBuilder<PostBloc, PostState>(
                builder: (context, state) {
                  // Use the improved BLoC logic
                  if (state is PostsLoaded) {
                    if (state.posts.isEmpty) {
                      return const Center(child: Text('No posts yet!'));
                    }
                    return ListView.builder(
                      itemCount: state.posts.length,
                      itemBuilder: (context, index) {
                        final post = state.posts[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // User info
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: theme.colorScheme.surface,
                                    child: Text(
                                      post.username.isEmpty
                                          ? '?'
                                          : post.username[0].toUpperCase(),
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          post.username,
                                          style: textTheme.titleLarge?.copyWith(
                                            fontSize: 16,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          _formatTimestamp(post.timestamp),
                                          style: textTheme.labelSmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.more_horiz,
                                      size: 20,
                                    ),
                                    onPressed: () {},
                                    constraints: const BoxConstraints(),
                                    padding: EdgeInsets.zero,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              // Post content
                              Text(
                                post.content,
                                style: textTheme.bodyLarge?.copyWith(
                                  fontSize: 14,
                                  height: 1.3,
                                ),
                                maxLines: 10,
                                overflow: TextOverflow.ellipsis,
                              ),

                              // Post image
                              if (post.imageUrl != null) ...[
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    post.imageUrl!,
                                    width: double.infinity,
                                    height: 180,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 180,
                                        color: theme.colorScheme.surface,
                                        child: const Icon(
                                          Icons.image,
                                          size: 40,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],

                              const SizedBox(height: 8),

                              // Action buttons
                              Row(
                                children: [
                                  _ActionButton(
                                    icon: post.isLiked
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    label: post.likesCount.toString(),
                                    color: post.isLiked
                                        ? theme.colorScheme.primary
                                        : theme.iconTheme.color,
                                    onTap: () {
                                      context.read<PostBloc>().add(
                                        LikePostEvent(post.id),
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 16),
                                  _ActionButton(
                                    icon: Icons.chat_bubble_outline,
                                    label: post.commentsCount.toString(),
                                    onTap: () {},
                                  ),
                                  const SizedBox(width: 16),
                                  _ActionButton(
                                    icon: Icons.share_outlined,
                                    label: post.sharesCount.toString(),
                                    onTap: () {},
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  }

                  if (state is PostError) {
                    return Center(child: Text(state.message));
                  }

                  // Default: covers PostInitial and PostLoading
                  return const Center(child: CircularProgressIndicator());
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    // This logic is fine, no changes needed.
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inHours < 1) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else {
      return '${difference.inDays}d';
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Get theme styles
    final textTheme = Theme.of(context).textTheme;
    final defaultColor = Theme.of(context).iconTheme.color;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color ?? defaultColor),
            const SizedBox(width: 4),
            Text(
              label,
              // Use theme style
              style: textTheme.labelSmall?.copyWith(
                color: color ?? defaultColor,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
