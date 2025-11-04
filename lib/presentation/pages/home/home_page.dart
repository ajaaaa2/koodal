import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/bloc/notification/notification_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';

// --- Blocs ---
import 'package:flutter_application_1/presentation/bloc/navigation/navigation_cubit.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_event.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_state.dart';
import 'package:flutter_application_1/presentation/bloc/story/story_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/story/story_event.dart';
import 'package:flutter_application_1/presentation/bloc/story/story_state.dart';
import 'package:flutter_application_1/presentation/bloc/notification/notification_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/notification/notification_state.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';

// --- Pages ---
import 'package:flutter_application_1/presentation/pages/notifications/notifications_page.dart';
import 'package:flutter_application_1/presentation/pages/post/post_detail_page.dart';
import 'package:flutter_application_1/presentation/pages/story/story_viewer.dart';

// --- Widgets ---
import 'package:flutter_application_1/presentation/widgets/post_card.dart';
import 'package:flutter_application_1/presentation/widgets/skeleton_loader.dart';
import 'package:flutter_application_1/core/widgets/empty_state.dart';

// --- Utils ---
import 'package:flutter_application_1/core/utils/constants.dart';

class ModernHomePage extends StatefulWidget {
  const ModernHomePage({Key? key}) : super(key: key);

  @override
  State<ModernHomePage> createState() => _ModernHomePageState();
}

class _ModernHomePageState extends State<ModernHomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _likeAnimationController;
  String? _animatingPostId;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    context.read<PostBloc>().add(LoadPostsEvent());
    context.read<StoryBloc>().add(LoadStoriesEvent());
    context.read<NotificationBloc>().add(LoadNotificationsEvent());

    _likeAnimationController = AnimationController(
      vsync: this,
      duration: AppConstants.mediumDuration,
    );
  }

  @override
  void dispose() {
    _likeAnimationController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    context.read<PostBloc>().add(LoadPostsEvent());
    context.read<StoryBloc>().add(LoadStoriesEvent());
    context.read<NotificationBloc>().add(LoadNotificationsEvent());
  }

  void _handleDoubleTapLike(String postId) {
    setState(() => _animatingPostId = postId);
    _likeAnimationController.forward(from: 0).then((_) {
      setState(() => _animatingPostId = null);
    });
    context.read<PostBloc>().add(LikePostEvent(postId));
  }

  Future<void> _addStory() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera, color: Colors.white),
              title: const Text('Take Photo', style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.white),
              title: const Text('Choose from Gallery', style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final XFile? image = await _picker.pickImage(source: source);

    if (image != null && mounted) {
      context.read<StoryBloc>().add(AddStoryEvent(image));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<StoryBloc, StoryState>(
      listener: (context, state) {
        if (state is StoryAddedSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Story added successfully!')),
          );
        } else if (state is StoryError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to add story')),
          );
        }
      },
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: _onRefresh,
          color: AppConstants.purpleGradient[0],
          backgroundColor: theme.scaffoldBackgroundColor,
          child: CustomScrollView(
            slivers: [
              _buildAppBar(context),
              _buildStoriesSection(context),
              _divider(theme),
              _buildPostFeed(context),
            ],
          ),
        ),
      ),
    );
  }

  // --- Modular Sections ---

  SliverAppBar _buildAppBar(BuildContext context) {
    final theme = Theme.of(context);

    return SliverAppBar(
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
        BlocBuilder<NotificationBloc, NotificationState>(
          builder: (context, state) {
            int notificationCount = 0;
            if (state is NotificationsLoaded) {
              notificationCount = state.notifications.length;
            }

            return IconButton(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notification_add_rounded, size: 28),
                  if (notificationCount > 0)
                    Positioned(
                      right: -4,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.all(AppConstants.smallPadding / 2),
                        decoration: BoxDecoration(
                          color: AppConstants.pinkGradient[1],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.scaffoldBackgroundColor,
                            width: 1.5,
                          ),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          notificationCount.toString(),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => NotificationsPage()),
                );
              },
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.send_outlined, size: 28),
          onPressed: () {
            context.read<NavigationCubit>().navigateTo(3);
          },
        ),
        const SizedBox(width: AppConstants.smallPadding),
      ],
    );
  }

  SliverToBoxAdapter _divider(ThemeData theme) {
    return SliverToBoxAdapter(
      child: Container(
        height: 1,
        margin: const EdgeInsets.symmetric(vertical: AppConstants.smallPadding),
        color: theme.dividerColor,
      ),
    );
  }

  SliverToBoxAdapter _buildStoriesSection(BuildContext context) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 110,
        child: BlocBuilder<StoryBloc, StoryState>(
          builder: (context, state) {
            if (state is StoryLoading || state is StoryInitial) {
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.buttonRadius,
                  vertical: AppConstants.smallPadding,
                ),
                itemCount: 5,
                itemBuilder: (context, index) => const StoryItemSkeleton(),
              );
            }

            if (state is StoryError) {
              return const Center(
                child: EmptyState(
                  icon: Icons.error_outline,
                  title: 'Could not load stories',
                  message: 'Please try again later',
                ),
              );
            }

            if (state is StoriesLoaded) {
              final profileState = context.watch<ProfileBloc>().state;

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: ListView.builder(
                  key: ValueKey(state.stories.length),
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.buttonRadius,
                    vertical: AppConstants.smallPadding,
                  ),
                  itemCount: state.stories.length,
                  itemBuilder: (context, index) {
                    final userStory = state.stories[index];

                    if (index == 0) {
                      String name = userStory.username;
                      String? avatarUrl = userStory.avatarUrl;

                      if (profileState is ProfileLoaded) {
                        name = profileState.user.name;
                        avatarUrl = profileState.user.avatarUrl;
                      }

                      return GestureDetector(
                        onTap: _addStory,
                        child: _StoryItem(
                          name: name,
                          imageUrl: avatarUrl ?? 'https://picsum.photos/seed/100/200/200',
                          isYourStory: true,
                          hasNewStory: userStory.stories.length <= 1,
                        ),
                      );
                    }

                    final heroTag = 'home_${userStory.userId}_$index';
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            opaque: false,
                            pageBuilder: (context, _, __) => StoryViewer(
                              userStories: state.stories,
                              initialUserIndex: index,
                              heroTagSource: 'home',
                            ),
                          ),
                        );
                      },
                      child: Hero(
                        tag: heroTag,
                        child: _StoryItem(
                          name: userStory.username,
                          imageUrl: userStory.avatarUrl,
                          isYourStory: false,
                        ),
                      ),
                    );
                  },
                ),
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildPostFeed(BuildContext context) {
    return BlocBuilder<PostBloc, PostState>(
      builder: (context, state) {
        if (state is PostLoading || state is PostInitial) {
          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => const PostCardSkeleton(),
              childCount: 3,
            ),
          );
        }

        if (state is PostError) {
          return SliverFillRemaining(
            child: EmptyState(
              icon: Icons.error_outline,
              title: 'Could Not Load Feed',
              message: state.message,
              actionLabel: 'Try Again',
              onAction: () => context.read<PostBloc>().add(LoadPostsEvent()),
            ),
          );
        }

        if (state is PostsLoaded) {
          if (state.posts.isEmpty) {
            return const SliverFillRemaining(
              child: EmptyState(
                icon: Icons.explore_outlined,
                title: 'Nothing Here Yet',
                message: 'Be the first one to post!',
              ),
            );
          }

          return SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final post = state.posts[index];
              return PostCard(
                post: post,
                isAnimating: _animatingPostId == post.id,
                isDetailView: false,
                onDoubleTap: () => _handleDoubleTapLike(post.id),
                onLike: () => context.read<PostBloc>().add(LikePostEvent(post.id)),
                onComment: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PostDetailPage(postId: post.id),
                    ),
                  );
                },
                onShare: () {},
                onBookmark: () {},
                onMore: () {},
              );
            }, childCount: state.posts.length),
          );
        }

        return const SliverFillRemaining(
          child: Center(child: Text('An unknown error occurred.')),
        );
      },
    );
  }
}

// --- Story Item Widget ---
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.smallPadding / 1.33,
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: hasNewStory && !isYourStory
                      ? const LinearGradient(
                          colors: AppConstants.pinkGradient,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  border: !hasNewStory && !isYourStory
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
                      image: CachedNetworkImageProvider(imageUrl),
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
                      color: Theme.of(context).colorScheme.primary,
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
          const SizedBox(height: AppConstants.smallPadding / 2),
          SizedBox(
            width: 70,
            child: Text(
              isYourStory ? 'Your Story' : name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: (hasNewStory || isYourStory)
                    ? Colors.white
                    : Colors.grey.shade600,
                fontWeight: (hasNewStory || isYourStory)
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
