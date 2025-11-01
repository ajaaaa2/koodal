import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/story_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';
// --- ADDED IMPORT ---
import 'package:flutter_application_1/presentation/bloc/navigation/navigation_cubit.dart';

// --- Main PageView Widget ---
class StoryViewer extends StatefulWidget {
  final List<UserStoryModel> userStories;
  final int initialUserIndex;
  // --- 1. ADD A SOURCE IDENTIFIER ---
  // We add this to make the Hero tags unique between HomePage and ProfilePage
  final String heroTagSource;

  const StoryViewer({
    Key? key,
    required this.userStories,
    this.initialUserIndex = 0,
    this.heroTagSource = 'story', // Default source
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
          return _StoryPage(
            key: ValueKey("story_${userStory.username}_$userIndex"),
            userStory: userStory,
            // --- 2. PASS THE UNIQUE TAG INFO DOWN ---
            heroTag: '${widget.heroTagSource}_${userStory.username}_$userIndex',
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
//  HELPER WIDGETS
// ===================================================================

class _StoryPage extends StatefulWidget {
  final UserStoryModel userStory;
  final VoidCallback onNextUser;
  final VoidCallback onPrevUser;
  // --- 3. ADD heroTag ---
  final String heroTag;

  const _StoryPage({
    Key? key,
    required this.userStory,
    required this.onNextUser,
    required this.onPrevUser,
    required this.heroTag, // --- 4. REQUIRE IT ---
  }) : super(key: key);

  @override
  State<_StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends State<_StoryPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late FocusNode _focusNode;
  int _currentSegmentIndex = 0;

  // --- ADDED STATE FOR FUNCTIONS ---
  late TextEditingController _textController;
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this);
    _focusNode = FocusNode();
    _textController = TextEditingController(); // --- INITIALIZE ---

    // Your robust FocusNode listener
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _pause();
      } else {
        _resume();
      }
    });

    // Your status listener
    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextSegment();
      }
    });

    // Your WidgetsBinding logic
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.userStory.stories.isNotEmpty) {
        _playStory(_currentSegmentIndex);
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _textController.dispose(); // --- FIX: ADDED CONTROLLER TO DISPOSE ---
    _animationController.dispose();
    super.dispose();
  }

  // Your robust _playStory logic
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

    // Reset like state for the new segment
    setState(() {
      _currentSegmentIndex = segmentIndex;
      _isLiked = false; // Reset like state when story changes
    });

    final story = widget.userStory.stories[_currentSegmentIndex];

    // Your image preloading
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

  // Your navigation logic
  void _nextSegment() {
    if (_animationController.isAnimating) return;
    _playStory(_currentSegmentIndex + 1);
  }

  void _prevSegment() {
    if (_animationController.isAnimating) return;
    _playStory(_currentSegmentIndex - 1);
  }

  // Your gesture controls
  void _pause() => _animationController.stop();
  void _resume() => _animationController.forward();

  // --- Like Function ---
  void _onLike() {
    setState(() {
      _isLiked = !_isLiked;
    });
    // --- FIX: SNACKBAR REMOVED AS REQUESTED ---
  }

  // --- Reply Function ---
  void _onSendReply() {
    if (_textController.text.isEmpty) return;

    print(
      'Sending reply to ${widget.userStory.username}: ${_textController.text}',
    );

    _focusNode.unfocus();
    _textController.clear();

    // --- FIX: SNACKBAR REMOVED AS REQUESTED ---
  }

  @override
  Widget build(BuildContext context) {
    // Your empty check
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
        if (details.delta.dy > 10) Navigator.pop(context);
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          // --- Story Image (Your robust logic) ---
          Image.network(
            story.imageUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            },
            errorBuilder: (context, error, stackTrace) => const Center(
              child: Icon(Icons.broken_image, color: Colors.white54, size: 60),
            ),
          ),

          _buildGradient(Alignment.topCenter),
          _buildGradient(Alignment.bottomCenter),

          // --- FIX: TAP ZONES GO FIRST (IN THE BACKGROUND) ---
          Positioned.fill(
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _prevSegment,
                    onLongPressStart: (_) => _pause(),
                    onLongPressEnd: (_) => _resume(),
                  ),
                ),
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

          // --- FIX: HEADER AND FOOTER GO ON TOP OF TAP ZONES ---
          Positioned(
            top: 50,
            left: 12,
            right: 12,
            child: _StoryHeader(
              userStory: widget.userStory,
              animationController: _animationController,
              currentSegmentIndex: _currentSegmentIndex,
              // --- 5. PASS THE TAG TO THE HEADER ---
              heroTag: widget.heroTag,
            ),
          ),

          Positioned(
            bottom: 0,
            left: 12,
            right: 12,
            child: _StoryFooter(
              focusNode: _focusNode,
              controller: _textController, // Pass controller
              isLiked: _isLiked, // Pass like state
              onLike: _onLike, // Pass like callback
              onSend: _onSendReply, // Pass send callback
              onPause: _pause,
              onResume: _resume,
            ),
          ),
        ],
      ),
    );
  }

  // Your gradient builder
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

// --- Header Widget ---
class _StoryHeader extends StatelessWidget {
  final UserStoryModel userStory;
  final AnimationController animationController;
  final int currentSegmentIndex;
  // --- 6. ADD heroTag ---
  final String heroTag;

  const _StoryHeader({
    required this.userStory,
    required this.animationController,
    required this.currentSegmentIndex,
    required this.heroTag, // --- 7. REQUIRE IT ---
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Your progress bar logic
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
        // --- ADDED GESTUREDETECTOR FOR PROFILE NAVIGATION ---
        GestureDetector(
          onTap: () {
            // Close the story viewer first
            Navigator.pop(context);
            // Navigate to the main profile tab (index 4)
            context.read<NavigationCubit>().navigateTo(4);
          },
          // Use a transparent background to make the whole row tappable
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: [
              // Your Hero tag
              Hero(
                // --- 8. USE THE NEW, UNIQUE TAG ---
                tag: heroTag,
                child: CircleAvatar(
                  radius: 18,
                  backgroundImage: userStory.avatarUrl.isNotEmpty
                      ? NetworkImage(userStory.avatarUrl)
                      : null,
                  backgroundColor: Colors.grey[800],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  userStory.username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// --- Progress Bar ---
class _ProgressBar extends StatelessWidget {
  // ... (This widget is complete and correct)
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

// --- Footer Widget ---
class _StoryFooter extends StatelessWidget {
  final FocusNode focusNode;
  final VoidCallback onPause;
  final VoidCallback onResume;
  // --- ADDED NEW PARAMETERS ---
  final TextEditingController controller;
  final bool isLiked;
  final VoidCallback onLike;
  final VoidCallback onSend;

  const _StoryFooter({
    required this.focusNode,
    required this.onPause,
    required this.onResume,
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
          // Your profile avatar logic
          BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, state) {
              String? avatarUrl;
              if (state is ProfileLoaded) {
                avatarUrl = state.user.avatarUrl;
              }
              return CircleAvatar(
                radius: 18,
                backgroundImage: (avatarUrl?.isNotEmpty ?? false)
                    ? NetworkImage(avatarUrl!)
                    : null,
                backgroundColor: const Color(0xFF2D2D2D),
              );
            },
          ),
          const SizedBox(width: 12),
          // Your text field logic
          Expanded(
            child: TextField(
              focusNode: focusNode,
              controller: controller, // --- SET CONTROLLER ---
              decoration: InputDecoration(
                hintText: 'Send message...',
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
                border: InputBorder.none,
                filled: true,
                fillColor: Colors.transparent,
                isDense: true,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.8)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: Colors.white, width: 2),
                ),
              ),
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
          IconButton(
            // --- UPDATE ICON & COLOR ---
            icon: Icon(
              isLiked ? Icons.favorite : Icons.favorite_border,
              color: isLiked ? Colors.red : Colors.white,
              size: 28,
            ),
            // --- SET ONPRESSED ---
            onPressed: onLike,
          ),
          IconButton(
            icon: const Icon(
              Icons.send_outlined,
              color: Colors.white,
              size: 28,
            ),
            // --- SET ONPRESSED ---
            onPressed: onSend,
          ),
        ],
      ),
    );
  }
}