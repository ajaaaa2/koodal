// lib/presentation/widgets/post_card.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_application_1/data/models/post_model.dart';
import 'package:flutter_application_1/core/utils/formatters.dart';

// --- 1. ADD IMPORTS FOR NAVIGATION ---
import 'package:flutter_application_1/presentation/pages/profile/profile_page.dart';
import 'package:flutter_application_1/presentation/bloc/navigation/navigation_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PostCard extends StatelessWidget {
  final PostModel post;
  final bool isAnimating;
  final bool isDetailView; // Flag to handle variations
  final VoidCallback onDoubleTap;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onBookmark;
  final VoidCallback onMore;

  const PostCard({
    Key? key,
    required this.post,
    this.isAnimating = false,
    this.isDetailView = false,
    required this.onDoubleTap,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onBookmark,
    required this.onMore,
  }) : super(key: key);

  // --- 2. CREATE A NAVIGATION FUNCTION ---
  void _navigateToProfile(BuildContext context, String userId) {
    // Check if the user is already on the profile tab
    final currentTabIndex = context.read<NavigationCubit>().state;
    if (currentTabIndex == 4) {
      // If we are on the profile tab, just push a new profile page
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ModernProfilePage(userId: userId),
        ),
      );
    } else {
      // If we are on any other tab, we can *either*
      // 1. Switch to the profile tab (and let it load the user)
      // 2. Push a new page on top of the current tab
      
      // Let's go with option 2 (pushing a new page) as it's simpler
      // and feels more natural from a feed.
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ModernProfilePage(userId: userId),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(bottom: isDetailView ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- 3. WRAP User Header in GestureDetector ---
          GestureDetector(
            onTap: () => _navigateToProfile(context, post.userId),
            behavior: HitTestBehavior.opaque, // Makes the whole area tappable
            child: Padding(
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
                          Formatters.formatPostTimestamp(post.timestamp),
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
                    onPressed: onMore,
                  ),
                ],
              ),
            ),
          ),
          // --- END OF GESTUREDETECTOR WRAP ---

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
                _ActionButton(
                  icon: isDetailView
                      ? Icons.chat_bubble // Solid icon for detail view
                      : Icons.chat_bubble_outline,
                  color: isDetailView ? const Color(0xFF6C5CE7) : null,
                  onTap: onComment,
                ),
                const SizedBox(width: 16),
                _ActionButton(icon: Icons.send_outlined, onTap: onShare),
                const Spacer(),
                _ActionButton(icon: Icons.bookmark_border, onTap: onBookmark),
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
              maxLines: isDetailView ? null : 2, // No line limit in detail view
              overflow: isDetailView ? TextOverflow.visible : TextOverflow.ellipsis,
            ),
          ),

          // --- Show EITHER 'View Comments' OR full timestamp ---
          if (isDetailView)
            // Show full timestamp in detail view
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                DateFormat('MMMM d, yyyy \'at\' h:mm a').format(post.timestamp),
                style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
              ),
            )
          else if (post.commentsCount > 0)
            // Show 'View Comments' in list view
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: onComment,
                child: Text(
                  'View all ${post.commentsCount} comments',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// --- This helper widget is now public ---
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