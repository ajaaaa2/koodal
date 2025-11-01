// lib/presentation/pages/post/post_detail_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_application_1/core/utils/formatters.dart';
import 'package:flutter_application_1/presentation/widgets/post_card.dart';

import 'package:flutter_application_1/data/models/post_model.dart';
import 'package:flutter_application_1/data/models/comment_model.dart'; // <-- ADD THIS
import 'package:flutter_application_1/presentation/bloc/post/post_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_event.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_state.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';
import 'package:flutter_application_1/core/widgets/loading_widget.dart';
import 'package:flutter_application_1/core/widgets/empty_state.dart'; // <-- ADD THIS

// --- Mock Data was DELETED from here ---

class PostDetailPage extends StatefulWidget {
  final String postId;

  const PostDetailPage({Key? key, required this.postId}) : super(key: key);

  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _commentController = TextEditingController();

  late AnimationController _likeAnimationController;
  String? _animatingPostId;

  // --- Mock comment list was DELETED from here ---

  @override
  void initState() {
    super.initState();
    // --- ADD THIS to load the comments ---
    context.read<PostBloc>().add(LoadCommentsEvent(widget.postId));
    
    _likeAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    _likeAnimationController.dispose();
    super.dispose();
  }

  void _handleDoubleTapLike(String postId) {
    setState(() => _animatingPostId = postId);
    _likeAnimationController.forward(from: 0).then((_) {
      setState(() => _animatingPostId = null);
    });
    context.read<PostBloc>().add(LikePostEvent(postId));
  }

  void _submitComment() {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    context.read<PostBloc>().add(CommentPostEvent(widget.postId, content));

    _commentController.clear();
    FocusScope.of(context).unfocus();

    // We don't need the SnackBar anymore,
    // the UI will update optimistically!
  }

  @override
  Widget build(BuildContext context) {
    // --- LISTEN FOR COMMENT ERRORS ---
    return BlocListener<PostBloc, PostState>(
      listener: (context, state) {
        if (state is CommentError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${state.message}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      // --- BUILD THE POST ---
      child: BlocBuilder<PostBloc, PostState>(
        // Only rebuild this part for Post states
        buildWhen: (prev, curr) =>
            curr is PostsLoaded ||
            curr is PostLoading ||
            curr is PostInitial ||
            curr is PostError,
        builder: (context, state) {
          PostModel? post;
          if (state is PostsLoaded) {
            try {
              post = state.posts.firstWhere((p) => p.id == widget.postId);
            } catch (e) {
              post = null;
            }
          }

          if (post == null) {
            return Scaffold(
              appBar: AppBar(),
              body: const LoadingWidget(message: 'Loading post...'),
            );
          }

          // --- Main Page UI ---
          return Scaffold(
            appBar: AppBar(
              title: const Text(
                'Post',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- The Original Post Card ---
                        PostCard(
                          post: post,
                          isAnimating: _animatingPostId == post.id,
                          isDetailView: true,
                          onDoubleTap: () => _handleDoubleTapLike(post!.id),
                          onLike: () => context
                              .read<PostBloc>()
                              .add(LikePostEvent(post!.id)),
                          onComment: () {},
                          onShare: () {},
                          onBookmark: () {},
                          onMore: () {},
                        ),

                        const Divider(height: 1),

                        // --- BUILD THE COMMENTS ---
                        // This BlocBuilder rebuilds *only* for comment states
                        BlocBuilder<PostBloc, PostState>(
                          buildWhen: (prev, curr) =>
                              curr is CommentsLoading ||
                              curr is CommentsLoaded ||
                              curr is CommentError,
                          builder: (context, commentState) {
                            if (commentState is CommentsLoading) {
                              return const Padding(
                                padding: EdgeInsets.all(32.0),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }

                            if (commentState is CommentError) {
                              return EmptyState(
                                icon: Icons.error_outline,
                                title: 'Could Not Load Comments',
                                message: commentState.message,
                                actionLabel: 'Try Again',
                                onAction: () {
                                  context
                                      .read<PostBloc>()
                                      .add(LoadCommentsEvent(widget.postId));
                                },
                              );
                            }

                            if (commentState is CommentsLoaded) {
                              if (commentState.comments.isEmpty) {
                                return const EmptyState(
                                  icon: Icons.chat_bubble_outline,
                                  title: 'No Comments Yet',
                                  message: 'Be the first to comment.',
                                );
                              }
                              
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Text(
                                      'Comments (${commentState.comments.length})',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                  ),
                                  _CommentList(comments: commentState.comments),
                                ],
                              );
                            }
                            
                            // Default state (e.g., PostInitial)
                            return const Padding(
                              padding: EdgeInsets.all(32.0),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // --- Comment Input Bar ---
                _CommentInputBar(
                  controller: _commentController,
                  onSubmit: _submitComment,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ===================================================================
//
//  HELPER WIDGETS
//
// ===================================================================

// --- Renders the list of REAL comments ---
class _CommentList extends StatelessWidget {
  // --- UPDATED TYPE ---
  final List<CommentModel> comments;
  const _CommentList({required this.comments});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: comments.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final comment = comments[index];
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(
                  'https://picsum.photos/seed/${comment.avatarSeed}/100/100',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Comment bubble
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(
                              color: Colors.grey.shade300, fontSize: 14),
                          children: [
                            TextSpan(
                              text: '${comment.username} ',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(text: comment.content),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Timestamp and actions
                    Row(
                      children: [
                        Text(
                          Formatters.formatNotificationTimestamp(
                              comment.timestamp),
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          'Reply',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Like comment button
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.favorite_border,
                  size: 16,
                  color: Color(0xFF9E9E9E),
                ),
                onPressed: () {},
              )
            ],
          ),
        );
      },
    );
  }
}

// --- Renders the text field at the bottom ---
class _CommentInputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmit;

  const _CommentInputBar({required this.controller, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12).copyWith(
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        border: Border(
          top: BorderSide(color: Colors.grey.shade800, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Get the user's avatar from ProfileBloc
          BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, state) {
              String? avatarUrl;
              if (state is ProfileLoaded) {
                avatarUrl = state.user.avatarUrl;
              }
              return CircleAvatar(
                radius: 18,
                backgroundImage:
                    avatarUrl != null ? NetworkImage(avatarUrl) : null,
                backgroundColor: const Color(0xFF2D2D2D),
                child: avatarUrl == null
                    ? const Icon(Icons.person, size: 20)
                    : null,
              );
            },
          ),
          const SizedBox(width: 12),
          // Text field
          Expanded(
            child: TextField(
              controller: controller,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Add a comment...',
                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                border: InputBorder.none,
                filled: true,
                fillColor: const Color(0xFF121212),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: Color(0xFF6C5CE7), width: 1),
                ),
              ),
              maxLines: null, // Allows multiline
            ),
          ),
          const SizedBox(width: 8),
          // Send button
          GestureDetector(
            onTap: onSubmit,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}