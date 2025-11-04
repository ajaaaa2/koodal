// lib/presentation/pages/story/story_viewer.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/data/models/story_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';
import 'package:flutter_application_1/presentation/bloc/navigation/navigation_cubit.dart';
import 'package:flutter_application_1/presentation/pages/profile/profile_page.dart';

// --- Main PageView Widget ---
class StoryViewer extends StatefulWidget {
  final List<UserStoryModel> userStories;
  final int initialUserIndex;
  final String heroTagSource;

  const StoryViewer({
    Key? key,
    required this.userStories,
    this.initialUserIndex = 0,
    this.heroTagSource = 'story',
  }) : super(key: key);

  @override
  State<StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends State<StoryViewer> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialUserIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.userStories.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            "No stories available",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.userStories.length,
        itemBuilder: (context, userIndex) {
          final userStory = widget.userStories[userIndex];
          // FIX: Use the new unique userId
          final uniqueId = userStory.userId;

          return _StoryPage(
            key: ValueKey("story_${uniqueId}_$userIndex"),
            userStory: userStory,
            heroTag: '${widget.heroTagSource}_${uniqueId}_$userIndex',
            onNextUser: () {
              if (userIndex + 1 < widget.userStories.length) {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeIn,
                );
              } else {
                Navigator.pop(context);
              }
            },
            onPrevUser: () {
              if (userIndex - 1 >= 0) {
                _pageController.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeIn,
                );
              } else {
                Navigator.pop(context);
              }
            },
          );
        },
      ),
    );
  }
}

// ===================================================================
//  STORY PAGE - Individual User's Stories
// ===================================================================

class _StoryPage extends StatefulWidget {
  final UserStoryModel userStory;
  final VoidCallback onNextUser;
  final VoidCallback onPrevUser;
  final String heroTag;

  const _StoryPage({
    Key? key,
    required this.userStory,
    required this.onNextUser,
    required this.onPrevUser,
    required this.heroTag,
  }) : super(key: key);

  @override
  State<_StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends State<_StoryPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late FocusNode _focusNode;
  late TextEditingController _textController;
  int _currentSegmentIndex = 0;
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this);
    _focusNode = FocusNode();
    _textController = TextEditingController();

    // Pause when keyboard opens
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _pause();
      } else {
        _resume();
      }
    });

    // Auto-advance when story completes
    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextSegment();
      }
    });

    // Start playing after build completes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.userStory.stories.isNotEmpty) {
        _playStory(_currentSegmentIndex);
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _textController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _playStory(int segmentIndex) {
    if (!mounted) return;
    if (widget.userStory.stories.isEmpty) {
      widget.onNextUser();
      return;
    }
    if (segmentIndex >= widget.userStory.stories.length) {
      widget.onNextUser();
      return;
    }
    if (segmentIndex < 0) {
      widget.onPrevUser();
      return;
    }

    setState(() {
      _currentSegmentIndex = segmentIndex;
      _isLiked = false;
    });

    final story = widget.userStory.stories[_currentSegmentIndex];

    // Preload next image
    if (_currentSegmentIndex + 1 < widget.userStory.stories.length) {
      precacheImage(
        NetworkImage(
          widget.userStory.stories[_currentSegmentIndex + 1].imageUrl,
        ),
        context,
      );
    }

    _animationController
      ..duration = story.duration
      ..forward(from: 0);
  }

  void _nextSegment() {
    if (_animationController.isAnimating) return;
    _playStory(_currentSegmentIndex + 1);
  }

  void _prevSegment() {
    if (_animationController.isAnimating) return;
    _playStory(_currentSegmentIndex - 1);
  }

  void _pause() => _animationController.stop();
  void _resume() => _animationController.forward();

  void _onLike() {
    HapticFeedback.lightImpact();
    setState(() {
      _isLiked = !_isLiked;
    });
  }

  void _onSendReply() {
    if (_textController.text.trim().isEmpty) return;

    HapticFeedback.mediumImpact();

    // TODO: Send reply to backend
    debugPrint(
      'Sending reply to ${widget.userStory.username}: ${_textController.text}',
    );

    _focusNode.unfocus();
    _textController.clear();

    // Show brief confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reply sent to ${widget.userStory.username}'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.white.withOpacity(0.2),
      ),
    );
  }

  // --- THIS IS THE FIX ---
  // Navigate to profile when tapping avatar/username
  void _navigateToProfile() {
    // Close story viewer first
    Navigator.pop(context);

    // Use the userId from the widget's UserStoryModel
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ModernProfilePage(
          userId: widget.userStory.userId, // <-- USE THE CORRECT USER ID
        ),
      ),
    );
  }
  // --- END OF FIX ---

  @override
  Widget build(BuildContext context) {
    if (widget.userStory.stories.isEmpty) {
      return const Center(
        child: Text(
          "No stories available",
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    final story = widget.userStory.stories[_currentSegmentIndex];

    return GestureDetector(
      onVerticalDragUpdate: (details) {
        if (details.delta.dy > 10) {
          HapticFeedback.mediumImpact();
          Navigator.pop(context);
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Story Image
          Image.network(
            story.imageUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            },
            errorBuilder: (context, error, stackTrace) => Container(
              color: Colors.grey[900],
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.broken_image, color: Colors.white54, size: 60),
                    SizedBox(height: 16),
                    Text(
                      'Failed to load story',
                      style: TextStyle(color: Colors.white54),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Gradients
          _buildGradient(Alignment.topCenter),
          _buildGradient(Alignment.bottomCenter),

          // Tap zones (must be before UI elements)
          Positioned.fill(
            child: Row(
              children: [
                // Left third - Previous
                Expanded(
                  flex: 1,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _prevSegment,
                    onLongPressStart: (_) => _pause(),
                    onLongPressEnd: (_) => _resume(),
                  ),
                ),
                // Right two-thirds - Next
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _nextSegment,
                    onLongPressStart: (_) => _pause(),
                    onLongPressEnd: (_) => _resume(),
                  ),
                ),
              ],
            ),
          ),

          // Header (on top of tap zones)
          Positioned(
            top: 50,
            left: 12,
            right: 12,
            child: _StoryHeader(
              userStory: widget.userStory,
              animationController: _animationController,
              currentSegmentIndex: _currentSegmentIndex,
              heroTag: widget.heroTag,
              onProfileTap: _navigateToProfile,
            ),
          ),

          // Footer (on top of tap zones)
          Positioned(
            bottom: 0,
            left: 12,
            right: 12,
            child: _StoryFooter(
              focusNode: _focusNode,
              controller: _textController,
              isLiked: _isLiked,
              onLike: _onLike,
              onSend: _onSendReply,
            ),
          ),
        ],
      ),
    );
  }

  Container _buildGradient(Alignment alignment) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: alignment,
          end: alignment == Alignment.topCenter
              ? Alignment.bottomCenter
              : Alignment.topCenter,
          colors: [Colors.black.withAlpha(128), Colors.transparent],
          stops: const [0.0, 0.4],
        ),
      ),
    );
  }
}

// ===================================================================
//  HEADER - Progress bars, avatar, username, close button
// ===================================================================

class _StoryHeader extends StatelessWidget {
  final UserStoryModel userStory;
  final AnimationController animationController;
  final int currentSegmentIndex;
  final String heroTag;
  final VoidCallback onProfileTap;

  const _StoryHeader({
    required this.userStory,
    required this.animationController,
    required this.currentSegmentIndex,
    required this.heroTag,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Progress bars
        Row(
          children: List.generate(
            userStory.stories.length,
            (index) => Expanded(
              child: _ProgressBar(
                index: index,
                currentIndex: currentSegmentIndex,
                animationController: animationController,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // User info row - TAPPABLE
        GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onProfileTap();
          },
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: [
              Hero(
                tag: heroTag,
                child: CircleAvatar(
                  radius: 18,
                  backgroundImage: userStory.avatarUrl.isNotEmpty
                      ? NetworkImage(userStory.avatarUrl)
                      : null,
                  backgroundColor: Colors.grey[800],
                  child: userStory.avatarUrl.isEmpty
                      ? Text(
                          userStory.username[0].toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userStory.username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                      ),
                    ),
                    Text(
                      _getTimeAgo(),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                        shadows: const [
                          Shadow(color: Colors.black, blurRadius: 4),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getTimeAgo() {
    // Mock time - in production, get from story timestamp
    return '2h ago';
  }
}

// ===================================================================
//  PROGRESS BAR - Individual segment indicator
// ===================================================================

class _ProgressBar extends StatelessWidget {
  final int index;
  final int currentIndex;
  final AnimationController animationController;

  const _ProgressBar({
    required this.index,
    required this.currentIndex,
    required this.animationController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2.5,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.4),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Stack(
        children: [
          if (index == currentIndex)
            AnimatedBuilder(
              animation: animationController,
              builder: (context, child) {
                return FractionallySizedBox(
                  widthFactor: animationController.value,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              },
            )
          else if (index < currentIndex)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}

// ===================================================================
//  FOOTER - Reply input, like button, send button
// ===================================================================

class _StoryFooter extends StatelessWidget {
  final FocusNode focusNode;
  final TextEditingController controller;
  final bool isLiked;
  final VoidCallback onLike;
  final VoidCallback onSend;

  const _StoryFooter({
    required this.focusNode,
    required this.controller,
    required this.isLiked,
    required this.onLike,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom + 12;

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 12, 12, bottomPadding),
      child: Row(
        children: [
          // User avatar

          // Text input
          Expanded(
            child: TextField(
              focusNode: focusNode,
              controller: controller,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Send message...',
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
                border: InputBorder.none,
                filled: true,
                fillColor: Colors.transparent,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.8)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: Colors.white, width: 2),
                ),
              ),
            ),
          ),

          // Like button
          IconButton(
            icon: Icon(
              isLiked ? Icons.favorite : Icons.favorite_border,
              color: isLiked ? Colors.red : Colors.white,
              size: 28,
            ),
            onPressed: onLike,
          ),

          // Send button
          IconButton(
            icon: const Icon(
              Icons.send_outlined,
              color: Colors.white,
              size: 28,
            ),
            onPressed: onSend,
          ),
        ],
      ),
    );
  }
}
