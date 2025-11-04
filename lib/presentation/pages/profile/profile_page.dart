// presentation/pages/profile/profile_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/pages/post/post_detail_page.dart'; // <-- 1. ADD THIS IMPORT
import 'package:flutter_application_1/presentation/pages/profile/edit_profile_page.dart';
import 'package:flutter_application_1/presentation/pages/profile/settings_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// --- ADDED/CHANGED IMPORTS ---
import 'package:flutter_application_1/data/models/story_model.dart';
import 'package:flutter_application_1/presentation/pages/story/story_viewer.dart';
import 'package:flutter_application_1/presentation/bloc/story/story_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/story/story_event.dart';
import 'package:flutter_application_1/presentation/bloc/story/story_state.dart';
// --- ADDED GradientButton ---
import 'package:flutter_application_1/core/widgets/gradient_button.dart';
import 'package:flutter_application_1/core/utils/constants.dart';
// ---

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/profile/profile_bloc.dart';
import '../../bloc/profile/profile_event.dart';
import '../../bloc/profile/profile_state.dart';

// --- 2. ADD POST BLOC IMPORTS ---
import 'package:flutter_application_1/presentation/bloc/post/post_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_event.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_state.dart';
import 'package:flutter_application_1/core/widgets/loading_widget.dart'; // <-- 3. ADD LOADING WIDGET
// ---

// --- ADDED EmptyState import ---
import 'package:flutter_application_1/core/widgets/empty_state.dart';


class ModernProfilePage extends StatefulWidget {
  // ... (userId and constructor are unchanged)
  final String? userId;

  const ModernProfilePage({Key? key, this.userId}) : super(key: key);

  @override
  State<ModernProfilePage> createState() => _ModernProfilePageState();
}

class _ModernProfilePageState extends State<ModernProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late String _profileUserIdToLoad;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadProfileIfNeeded();
  }

  void _loadProfileIfNeeded() {
    final authState = context.read<AuthBloc>().state;

    // Determine which profile to load
    if (widget.userId != null) {
      _profileUserIdToLoad = widget.userId!;
    } else if (authState is AuthAuthenticated) {
      _profileUserIdToLoad = authState.userId;
    } else {
      // --- THIS IS THE FIX ---
      // NOT AUTHENTICATED and NO USER ID SPECIFIED
      // We can't load anything.
      // Dispatch an event with an invalid ID to force the
      // BLoC to emit a ProfileError state instead of hanging.
      context.read<ProfileBloc>().add(const LoadProfileEvent(''));
      return; // Stop execution
      // --- END OF FIX ---
    }

    final profileState = context.read<ProfileBloc>().state;

    // --- 4. UPDATE THIS LOGIC ---
    // Only skip loading profile if it's the right user
    bool profileNeedsLoad = true;
    if (profileState is ProfileLoaded &&
        profileState.user.id == _profileUserIdToLoad) {
      profileNeedsLoad = false;
    }

    if (profileNeedsLoad) {
      context.read<ProfileBloc>().add(LoadProfileEvent(_profileUserIdToLoad));
    }
    
    // Always load (or reload) stories and posts for this specific user
    context.read<StoryBloc>().add(LoadUserStoriesEvent(_profileUserIdToLoad));
    context.read<PostBloc>().add(LoadUserPostsEvent(_profileUserIdToLoad)); // <-- 5. DISPATCH NEW EVENT
  }

  // ... (_buildActionButtons method is unchanged)
  Widget _buildActionButtons(ProfileLoaded state, AuthAuthenticated authState) {
    final theme = Theme.of(context);
    final user = state.user;
    final isCurrentUser = user.id == authState.userId;

    if (isCurrentUser) {
      // --- THIS IS THE CURRENT USER'S PROFILE ---
      return Row(
        children: [
          Expanded(
            flex: 3,
            child: GradientButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditProfilePage(user: user),
                  ),
                );
              },
              gradientColors: AppConstants.purpleGradient,
              height: 44,
              borderRadius: 12,
              child: const Text(
                'Edit Profile',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.share_outlined),
              onPressed: () {},
            ),
          ),
        ],
      );
    } else {
      // --- THIS IS SOMEONE ELSE'S PROFILE ---
      return Row(
        children: [
          Expanded(
            flex: 3,
            child: GradientButton(
              onPressed: () {
                // --- DISPATCH THE FOLLOW EVENT ---
                context.read<ProfileBloc>().add(FollowUserEvent(user.id));
              },
              // --- CHANGE GRADIENT/TEXT BASED ON isFollowing ---
              gradientColors: user.isFollowing
                  ? [Colors.grey.shade800, Colors.grey.shade900]
                  : AppConstants.purpleGradient,
              height: 44,
              borderRadius: 12,
              child: Text(
                user.isFollowing ? 'Unfollow' : 'Follow',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: user.isFollowing ? Colors.grey.shade400 : Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.chat_bubble_outline),
              onPressed: () {
                // TODO: Navigate to chat page
              },
            ),
          ),
        ],
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    // ... (authState check is unchanged)
    final authState = context.watch<AuthBloc>().state;

    return Scaffold(
      body: BlocConsumer<ProfileBloc, ProfileState>(
        // ... (listenWhen/listener logic is unchanged)
        listenWhen: (prev, curr) {
          return curr is ProfileLoaded || curr is ProfileError;
        },
        listener: (context, state) {
          if (state is ProfileLoaded && state.user.id != _profileUserIdToLoad) {
            // The BLoC loaded a profile, but it's not the one we want
            // (e.g., it's the old one). Force a reload of the correct one.
            _loadProfileIfNeeded();
          } else if (state is ProfileError) {
            // Handle error, maybe pop back
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          // --- 6. UPDATE LOADING LOGIC ---
          // Show loading if profile is loading *and* we don't have a user yet.
          if (state is ProfileLoading && state is! ProfileLoaded) {
            return const LoadingWidget(message: 'Loading profile...');
          }
          // --- END UPDATE ---

          if (state is ProfileLoaded) {
            final user = state.user;
            final bool isCurrentUser =
                (authState is AuthAuthenticated) &&
                (user.id == authState.userId);

            return CustomScrollView(
              slivers: [
                // ... (SliverAppBar with Cover Photo/Avatar is unchanged)
                SliverAppBar(
                  expandedHeight: 280,
                  pinned: true,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  actions: isCurrentUser
                      ? [
                          IconButton(
                            icon: const Icon(Icons.settings_outlined),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ModernSettingsPage(),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.more_vert),
                            onPressed: () {},
                          ),
                        ]
                      : [
                          IconButton(
                            icon: const Icon(Icons.more_vert),
                            onPressed: () {
                              // TODO: Show "Report" or "Block"
                            },
                          ),
                        ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Cover Photo
                        Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF667eea),
                                Color(0xFF764ba2),
                                Color(0xFFf093fb),
                              ],
                            ),
                          ),
                          child: Image.network(
                            'https://picsum.photos/seed/cover/800/400',
                            fit: BoxFit.cover,
                            color: Colors.black.withOpacity(0.3),
                            colorBlendMode: BlendMode.darken,
                          ),
                        ),
                        // Gradient Overlay
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.5, 0.9, 1.0], // Adjust stops
                              colors: [
                                Colors.transparent,
                                Theme.of(
                                  context,
                                ).scaffoldBackgroundColor.withOpacity(0.8),
                                Theme.of(context).scaffoldBackgroundColor,
                              ],
                            ),
                          ),
                        ),
                        // Profile Picture
                        Positioned(
                          bottom: 20,
                          left: 20,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Theme.of(
                                  context,
                                ).scaffoldBackgroundColor,
                                width: 4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 60,
                              backgroundColor: const Color(0xFF6C5CE7),
                              backgroundImage: user.avatarUrl != null
                                  ? NetworkImage(user.avatarUrl!)
                                  : null,
                              child: user.avatarUrl == null
                                  ? Text(
                                      user.name[0].toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 40,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ... (SliverToBoxAdapter with Profile Info is unchanged)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        user.name,
                                        style: const TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Color(0xFF667eea),
                                              Color(0xFF764ba2),
                                            ],
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.verified,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    user.username,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Bio
                        Text(
                          user.bio ?? 'No bio yet',
                          style: const TextStyle(fontSize: 14, height: 1.4),
                        ),
                        const SizedBox(height: 16),

                        // Interests Tags
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: user.interests.map((interest) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF667eea),
                                    Color(0xFF764ba2),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                interest,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),

                        // Stats
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _StatColumn(
                              label: 'Posts',
                              value: user.postsCount.toString(),
                            ),
                            Container(
                              width: 1,
                              height: 50,
                              color: Colors.grey.shade800,
                            ),
                            _StatColumn(
                              label: 'Followers',
                              value: _formatCount(user.followersCount),
                            ),
                            Container(
                              width: 1,
                              height: 50,
                              color: Colors.grey.shade800,
                            ),
                            _StatColumn(
                              label: 'Following',
                              value: _formatCount(user.followingCount),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        if (authState is AuthAuthenticated)
                          _buildActionButtons(state, authState),
                      ],
                    ),
                  ),
                ),
                
                // ... (SliverToBoxAdapter for Highlights is removed/unchanged)

                // ... (SliverPersistentHeader for Tabs is unchanged)
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _StickyTabBarDelegate(
                    TabBar(
                      controller: _tabController,
                      indicatorColor: const Color(0xFF6C5CE7),
                      indicatorWeight: 3,
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.grey.shade600,
                      tabs: const [
                        Tab(icon: Icon(Icons.grid_on)),
                        Tab(icon: Icon(Icons.video_library_outlined)),
                        Tab(icon: Icon(Icons.person_pin_outlined)),
                        Tab(icon: Icon(Icons.bookmark_border)),
                      ],
                    ),
                  ),
                ),

                // Tab Content
                SliverFillRemaining(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // --- 7. REPLACE _buildPostsGrid ---
                      _buildPostsGrid(),
                      _buildVideosGrid(),
                      _buildTaggedGrid(),
                      // Show saved grid only for current user
                      isCurrentUser 
                        ? _buildSavedGrid()
                        : _buildPrivateTab(
                            icon: Icons.bookmark_border, 
                            title: 'Saved Posts are Private', 
                            message: 'Only ${user.name} can see their saved posts.'
                          ),
                    ],
                  ),
                ),
              ],
            );
          }

          if (state is ProfileError) {
            return Center(
              child: EmptyState(
                  icon: Icons.error_outline,
                  title: 'Could Not Load Profile',
                  message: state.message,
                  actionLabel: 'Try Again',
                  onAction: () {
                    _loadProfileIfNeeded();
                  },
              )
            );
          }

          // Fallback for Auth errors or other issues
          return const LoadingWidget(message: 'Loading profile...');
        },
      ),
    );
  }

  // ---
  // --- 8. FIX: Replaced mock GridView with a BlocBuilder
  // ---
  Widget _buildPostsGrid() {
    return BlocBuilder<PostBloc, PostState>(
      // Listen only to relevant states
      buildWhen: (prev, curr) => curr is PostLoading || curr is UserPostsLoaded || curr is PostError,
      builder: (context, state) {
        if (state is PostLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is UserPostsLoaded) {
          if (state.posts.isEmpty) {
            return const EmptyState(
              icon: Icons.grid_on,
              title: 'No Posts Yet',
              message: 'When this user shares a post, it will appear here.',
            );
          }

          // Build the grid
          return GridView.builder(
            padding: const EdgeInsets.all(4),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemCount: state.posts.length,
            itemBuilder: (context, index) {
              final post = state.posts[index];
              return GestureDetector(
                onTap: () {
                  // Navigate to the post detail page
                  // Note: This requires the main PostBloc to have the
                  // *full* post list, which it might not.
                  // A better solution would be to pass the PostModel
                  // or just the postId and have the detail page fetch it.
                  // For now, let's navigate.
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PostDetailPage(postId: post.id),
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade900,
                    image: post.imageUrl != null
                        ? DecorationImage(
                            image: NetworkImage(post.imageUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: post.imageUrl == null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              post.content,
                              style: const TextStyle(fontSize: 10),
                              maxLines: 5,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                      : null,
                ),
              );
            },
          );
        }

        if (state is PostError) {
           return EmptyState(
              icon: Icons.error_outline,
              title: 'Could Not Load Posts',
              message: state.message,
              actionLabel: 'Try Again',
              onAction: () {
                context.read<PostBloc>().add(LoadUserPostsEvent(_profileUserIdToLoad));
              },
            );
        }

        return const Center(child: Text('An unknown error occurred.'));
      },
    );
  }

  // ---
  // --- MOCK DATA FIX: Replaced mock GridView with an EmptyState.
  // ---
  Widget _buildVideosGrid() {
    // TODO: This should be replaced with a BlocBuilder for a "UserPostsBloc"
    // that fetches *videos* for this user.
    return const EmptyState(
      icon: Icons.video_library_outlined,
      title: 'No Videos Yet',
      message: 'When this user shares a video, it will appear here.',
    );
  }

  // ---
  // --- MOCK DATA FIX: Replaced mock GridView with an EmptyState.
  // ---
  Widget _buildTaggedGrid() {
    // TODO: This should be replaced with a BlocBuilder for a "UserPostsBloc"
    // that fetches *tagged posts* for this user.
    return const EmptyState(
      icon: Icons.person_pin_outlined,
      title: 'Not Tagged',
      message: 'This user hasn\'t been tagged in any posts yet.',
    );
  }

  Widget _buildSavedGrid() {
    // TODO: This should be a BlocBuilder for a "SavedPostsBloc"
    return const EmptyState(
      icon: Icons.bookmark_border,
      title: 'No Saved Posts',
      message: 'Bookmark posts you want to revisit later.',
    );
  }

  // --- 9. ADD HELPER for private tabs ---
  Widget _buildPrivateTab({
    required IconData icon,
    required String title,
    required String message
  }) {
    return EmptyState(
      icon: icon,
      title: title,
      message: message,
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;

  const _StatColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _HighlightItem extends StatelessWidget {
  final String imageUrl;
  final String title;

  const _HighlightItem({required this.imageUrl, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
              ),
            ),
            padding: const EdgeInsets.all(2),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
              padding: const EdgeInsets.all(2),
              child: CircleAvatar(backgroundImage: NetworkImage(imageUrl)),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _StickyTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) {
    return false;
  }
}