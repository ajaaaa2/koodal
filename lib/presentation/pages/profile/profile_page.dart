// presentation/pages/profile/profile_page.dart

import 'package:flutter/material.dart';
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

class ModernProfilePage extends StatefulWidget {
  // --- 1. ADD userId. This page can now show any profile ---
  final String? userId;

  // --- 2. UPDATE CONSTRUCTOR ---
  const ModernProfilePage({Key? key, this.userId}) : super(key: key);

  @override
  State<ModernProfilePage> createState() => _ModernProfilePageState();
}

class _ModernProfilePageState extends State<ModernProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  // --- 3. ADD a variable to store the ID we need to load ---
  late String _profileUserIdToLoad;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadProfileIfNeeded();
  }

  void _loadProfileIfNeeded() {
    final authState = context.read<AuthBloc>().state;

    // --- 4. DETERMINE WHICH USER ID TO LOAD ---
    if (widget.userId != null) {
      // If a userId was passed to the widget, load that one.
      _profileUserIdToLoad = widget.userId!;
    } else if (authState is AuthAuthenticated) {
      // Otherwise, load the authenticated user's profile.
      _profileUserIdToLoad = authState.userId;
    } else {
      // If no ID and not logged in, we can't load anything.
      print(
        "Cannot load profile, no user ID specified and user is not authenticated.",
      );
      return;
    }

    final profileState = context.read<ProfileBloc>().state;
    // Check if the correct profile is already loaded
    if (profileState is ProfileLoaded &&
        profileState.user.id == _profileUserIdToLoad) {
      // If profile is loaded, load user stories (highlights)
      context.read<StoryBloc>().add(LoadUserStoriesEvent(_profileUserIdToLoad));
      return;
    }

    // Dispatch profile load
    context.read<ProfileBloc>().add(LoadProfileEvent(_profileUserIdToLoad));
    // Also dispatch highlights load
    context.read<StoryBloc>().add(LoadUserStoriesEvent(_profileUserIdToLoad));
  }

  // --- 5. A HELPER WIDGET FOR ACTION BUTTONS ---
  // We'll use this to show the correct buttons (Follow vs Edit)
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
    // --- 6. GET AuthState to check who is logged in ---
    final authState = context.watch<AuthBloc>().state;

    return Scaffold(
      body: BlocConsumer<ProfileBloc, ProfileState>(
        // --- 7. LISTEN for profile load/error ---
        // This ensures if we navigate from one profile to another,
        // it reloads the correct data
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
        // --- 8. BUILD based on profile state ---
        builder: (context, state) {
          if (state is ProfileLoading && !(state is ProfileLoaded)) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ProfileLoaded) {
            final user = state.user;

            // --- 9. Check if it's the current user ---
            final bool isCurrentUser =
                (authState is AuthAuthenticated) &&
                (user.id == authState.userId);

            return CustomScrollView(
              slivers: [
                // Cover Photo with Avatar
                SliverAppBar(
                  expandedHeight: 280,
                  pinned: true,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  // --- 10. Show settings ONLY if it's the current user ---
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

                // Profile Info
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

                        // --- 11. USE THE HELPER WIDGET ---
                        // It will show the correct buttons
                        if (authState is AuthAuthenticated)
                          _buildActionButtons(state, authState),
                      ],
                    ),
                  ),
                ),

                // --- Story Highlights (UPDATED) ---
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'Highlights',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 90,
                        // --- WRAP WITH BLOCBUILDER ---
                        child: BlocBuilder<StoryBloc, StoryState>(
                          builder: (context, storyState) {
                            if (storyState is StoriesLoaded) {
                              return ListView.builder(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                itemCount: storyState.stories.length,
                                itemBuilder: (context, index) {
                                  final highlight = storyState.stories[index];

                                  // --- 12. (HERO FIX) CREATE UNIQUE TAG ---
                                  final heroTag =
                                      'profile_${highlight.username}_$index';

                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        PageRouteBuilder(
                                          opaque: false,
                                          pageBuilder: (context, _, __) =>
                                              StoryViewer(
                                                userStories: storyState.stories,
                                                initialUserIndex: index,
                                                // --- 13. (HERO FIX) PASS SOURCE TAG ---
                                                heroTagSource: 'profile',
                                              ),
                                        ),
                                      );
                                    },
                                    // --- 14. (HERO FIX) WRAP WITH HERO ---
                                    child: Hero(
                                      tag: heroTag,
                                      child: _HighlightItem(
                                        imageUrl: highlight.avatarUrl,
                                        title: highlight.username,
                                      ),
                                    ),
                                  );
                                },
                              );
                            }
                            // Show shimmer or loading
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Tabs
                SliverPersistentHeader(
                  // ... (Tabs code is unchanged)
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
                  // ... (TabBarView code is unchanged)
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildPostsGrid(),
                      _buildVideosGrid(),
                      _buildTaggedGrid(),
                      _buildSavedGrid(),
                    ],
                  ),
                ),
              ],
            );
          }

          if (state is ProfileError) {
            return Center(
              child: Text('Error loading profile: ${state.message}'),
            );
          }

          return const Center(child: Text('Something went wrong.'));
        },
      ),
    );
  }

  // ... (rest of file is identical: _build*Grid methods, _formatCount, dispose, _StatColumn, _HighlightItem, _StickyTabBarDelegate)

  Widget _buildPostsGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: 24,
      itemBuilder: (context, index) {
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              'https://picsum.photos/seed/${index + 200}/300/300',
              fit: BoxFit.cover,
            ),
            if (index % 7 == 0)
              Positioned(
                top: 8,
                right: 8,
                child: Icon(
                  Icons.video_library,
                  color: Colors.white,
                  shadows: [
                    Shadow(color: Colors.black.withOpacity(0.5), blurRadius: 4),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildVideosGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
        childAspectRatio: 0.6,
      ),
      itemCount: 12,
      itemBuilder: (context, index) {
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              'https://picsum.photos/seed/${index + 400}/300/500',
              fit: BoxFit.cover,
            ),
            const Center(
              child: Icon(
                Icons.play_circle_outline,
                size: 50,
                color: Colors.white,
              ),
            ),
            Positioned(
              bottom: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '2:34',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTaggedGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: 15,
      itemBuilder: (context, index) {
        return Image.network(
          'https://picsum.photos/seed/${index + 600}/300/300',
          fit: BoxFit.cover,
        );
      },
    );
  }

  Widget _buildSavedGrid() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade800, width: 2),
            ),
            child: const Icon(Icons.bookmark_border, size: 50),
          ),
          const SizedBox(height: 16),
          const Text(
            'Save posts for later',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Bookmark posts you want to revisit',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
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
