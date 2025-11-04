// lib/presentation/pages/post/post_detail_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_application_1/core/utils/formatters.dart';
import 'package:flutter_application_1/presentation/widgets/post_card.dart';

import 'package:flutter_application_1/data/models/post_model.dart';
import 'package:flutter_application_1/data/models/comment_model.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_event.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_state.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';
import 'package:flutter_application_1/core/widgets/loading_widget.dart';
import 'package:flutter_application_1/core/widgets/empty_state.dart';

class PostDetailPage extends StatefulWidget {
  final String postId;

  const PostDetailPage({Key? key, required this.postId}) : super(key: key);

  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  final TextEditingController _commentController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _likeAnimationController;
  String? _animatingPostId;
  bool _hasLoadedComments = false;

  @override
  void initState() {
    super.initState();
    // Load comments once
    _loadComments();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload comments if navigating back to this page
    if (!_hasLoadedComments) {
      _loadComments();
    }
  }

  void _loadComments() {
    context.read<PostBloc>().add(LoadCommentsEvent(widget.postId));
    _hasLoadedComments = true;
  }

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleDoubleTapLike(String postId) {
    HapticFeedback.mediumImpact();
    setState(() => _animatingPostId = postId);
    
    // Reset animation after 400ms
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) {
        setState(() => _animatingPostId = null);
      }
    });
    
    context.read<PostBloc>().add(LikePostEvent(postId));
  }

  void _submitComment() {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    HapticFeedback.lightImpact();
    
    context.read<PostBloc>().add(CommentPostEvent(widget.postId, content));
    _commentController.clear();
    FocusScope.of(context).unfocus();

    // Scroll to bottom after a short delay to show new comment
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PostBloc, PostState>(
      listener: (context, state) {
        if (state is CommentError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${state.message}'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: BlocBuilder<PostBloc, PostState>(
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
              appBar: AppBar(
                title: const Text(
                  'Post',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              body: state is PostError
                  ? EmptyState(
                      icon: Icons.error_outline,
                      title: 'Could Not Load Post',
                      message: state.message,
                      actionLabel: 'Try Again',
                      onAction: () {
                        context.read<PostBloc>().add(LoadPostsEvent());
                      },
                    )
                  : const LoadingWidget(message: 'Loading post...'),
            );
          }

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
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context);
                },
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    // TODO: Implement share functionality
                  },
                ),
              ],
            ),
            body: Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context.read<PostBloc>().add(LoadCommentsEvent(widget.postId));
                      await Future.delayed(const Duration(milliseconds: 500));
                    },
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // The Original Post Card
                          PostCard(
                            post: post,
                            isAnimating: _animatingPostId == post.id,
                            isDetailView: true,
                            onDoubleTap: () => _handleDoubleTapLike(post!.id),
                            onLike: () {
                              HapticFeedback.lightImpact();
                              context.read<PostBloc>().add(LikePostEvent(post!.id));
                            },
                            onComment: () {
                              // Scroll to comment input
                              FocusScope.of(context).requestFocus(FocusNode());
                            },
                            onShare: () {
                              HapticFeedback.lightImpact();
                              // TODO: Implement share
                            },
                            onBookmark: () {
                              HapticFeedback.lightImpact();
                              // TODO: Implement bookmark
                            },
                            onMore: () {
                              HapticFeedback.lightImpact();
                              _showPostOptions(context, post!);
                            },
                          ),

                          const Divider(height: 1),

                          // Comments Section
                          BlocBuilder<PostBloc, PostState>(
                            buildWhen: (prev, curr) =>
                                curr is CommentsLoading ||
                                curr is CommentsLoaded ||
                                curr is CommentError,
                            builder: (context, commentState) {
                              if (commentState is CommentsLoading) {
                                return const Padding(
                                  padding: EdgeInsets.all(32.0),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }

                              if (commentState is CommentError) {
                                return Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: EmptyState(
                                    icon: Icons.error_outline,
                                    title: 'Could Not Load Comments',
                                    message: commentState.message,
                                    actionLabel: 'Try Again',
                                    onAction: () {
                                      context.read<PostBloc>().add(
                                        LoadCommentsEvent(widget.postId),
                                      );
                                    },
                                  ),
                                );
                              }

                              if (commentState is CommentsLoaded) {
                                if (commentState.comments.isEmpty) {
                                  return const Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: EmptyState(
                                      icon: Icons.chat_bubble_outline,
                                      title: 'No Comments Yet',
                                      message: 'Be the first to comment on this post.',
                                    ),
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
                                    _CommentList(
                                      comments: commentState.comments,
                                    ),
                                    // Bottom padding for comment input
                                    const SizedBox(height: 80),
                                  ],
                                );
                              }

                              return const Padding(
                                padding: EdgeInsets.all(32.0),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Comment Input Bar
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

  void _showPostOptions(BuildContext context, PostModel post) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade800,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.bookmark_outline, color: Colors.white),
              title: const Text('Save Post'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement save
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Post saved!'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.link, color: Colors.white),
              title: const Text('Copy Link'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement copy link
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Link copied to clipboard'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.report_outlined, color: Colors.red),
              title: const Text('Report', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement report
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ===================================================================
//  COMMENT LIST - Renders all comments
// ===================================================================

class _CommentList extends StatelessWidget {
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
        return _CommentItem(comment: comment);
      },
    );
  }
}

// ===================================================================
//  COMMENT ITEM - Single comment display
// ===================================================================

class _CommentItem extends StatefulWidget {
  final CommentModel comment;
  const _CommentItem({required this.comment});

  @override
  State<_CommentItem> createState() => _CommentItemState();
}

class _CommentItemState extends State<_CommentItem> {
  bool _isLiked = false;
  int _likeCount = 0;

  void _toggleLike() {
    HapticFeedback.selectionClick();
    setState(() {
      _isLiked = !_isLiked;
      _likeCount += _isLiked ? 1 : -1;
    });
    // TODO: Send like to backend
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ========== THIS IS THE FIX ==========
          CircleAvatar(
            radius: 18,
            // Check if the URL is valid, otherwise use null
            backgroundImage: (widget.comment.avatarUrl != null && 
                                widget.comment.avatarUrl!.isNotEmpty)
                ? NetworkImage(widget.comment.avatarUrl!)
                : null,
            backgroundColor: Colors.grey.shade800,
            // Show user's initial if there is no image
            child: (widget.comment.avatarUrl == null || 
                     widget.comment.avatarUrl!.isEmpty)
                ? Text(
                    widget.comment.username.isNotEmpty
                        ? widget.comment.username[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  )
                : null,
          ),
          // ========== END OF FIX ==========
          const SizedBox(width: 12),
          
          // Comment content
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.comment.username,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.comment.content,
                        style: TextStyle(
                          color: Colors.grey.shade300,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                
                // Actions row
                Row(
                  children: [
                    Text(
                      Formatters.formatNotificationTimestamp(
                        widget.comment.timestamp,
                      ),
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(width: 16),
                    if (_likeCount > 0) ...[
                      Text(
                        '$_likeCount ${_likeCount == 1 ? 'like' : 'likes'}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    GestureDetector(
                      onTap: () {
                        // TODO: Implement reply to comment
                      },
                      child: Text(
                        'Reply',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          
          // Like button
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: Icon(
              _isLiked ? Icons.favorite : Icons.favorite_border,
              size: 16,
              color: _isLiked ? Colors.red : const Color(0xFF9E9E9E),
            ),
            onPressed: _toggleLike,
          ),
        ],
      ),
    );
  }
}

// ===================================================================
//  COMMENT INPUT BAR - Text field at bottom
// ===================================================================

class _CommentInputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmit;

  const _CommentInputBar({
    required this.controller,
    required this.onSubmit,
  });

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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // User avatar
          BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, state) {
              String? avatarUrl;
              String initial = '?';
              
              if (state is ProfileLoaded) {
                avatarUrl = state.user.avatarUrl;
                initial = state.user.name.isNotEmpty 
                    ? state.user.name[0].toUpperCase() 
                    : '?';
              }
              
              return CircleAvatar(
                radius: 18,
                backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
                    ? NetworkImage(avatarUrl)
                    : null,
                backgroundColor: const Color(0xFF2D2D2D),
                child: avatarUrl == null || avatarUrl.isEmpty
                    ? Text(
                        initial,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      )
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
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Add a comment...',
                hintStyle: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 14,
                ),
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
                  borderSide: const BorderSide(
                    color: Color(0xFF6C5CE7),
                    width: 1,
                  ),
                ),
              ),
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
              child: const Icon(
                Icons.send,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}