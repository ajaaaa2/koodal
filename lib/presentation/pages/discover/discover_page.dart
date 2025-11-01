// lib/presentation/pages/discover/discover_page.dart
import 'dart:async'; // <-- ADD
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/widgets/empty_state.dart'; // <-- ADD
import 'package:flutter_application_1/core/widgets/loading_widget.dart'; // <-- ADD
import 'package:flutter_application_1/data/models/user_model.dart'; // <-- ADD
import 'package:flutter_application_1/presentation/bloc/discover/discover_bloc.dart'; // <-- ADD
import 'package:flutter_application_1/presentation/bloc/discover/discover_event.dart'; // <-- ADD
import 'package:flutter_application_1/presentation/bloc/discover/discover_state.dart'; // <-- ADD
import 'package:flutter_application_1/presentation/pages/notifications/notifications_page.dart';
import 'package:flutter_application_1/presentation/pages/profile/profile_page.dart'; // <-- ADD
import 'package:flutter_bloc/flutter_bloc.dart'; // <-- ADD

// --- 1. CONVERT TO STATEFULWIDGET ---
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({Key? key}) : super(key: key);

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  // --- 2. ADD CONTROLLER ---
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  // --- 3. ADD DEBOUNCED SEARCH HANDLER ---
  void _onSearchChanged() {
    context.read<DiscoverBloc>().add(SearchUsersEvent(_searchController.text));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Discover',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                // (Notification button is unchanged)
                IconButton(
                  icon: Stack(
                    children: [
                      const Icon(Icons.notifications_outlined, size: 28),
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
                            '5',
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationsPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      // --- 4. UPDATE THE BODY ---
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 8, 16.0, 16.0),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: TextField(
                    controller: _searchController, // <-- ASSIGN CONTROLLER
                    decoration: InputDecoration(
                      hintText: 'Search people, interests...',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: Colors.grey.shade600,
                      ),
                      // --- ADD CLEAR BUTTON ---
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.close, color: Colors.grey.shade600),
                              onPressed: () {
                                _searchController.clear();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // --- 5. HIDE STATIC CONTENT IF SEARCHING ---
            if (_searchController.text.isEmpty) ...[
              // Live Section
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '🔴 Live Now',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text('See All'),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 180,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: 4,
                        itemBuilder: (context, index) {
                          final titles = [
                            'Robbinsoh',
                            'Nathan S',
                            'Budiarti',
                            'Alex',
                          ];
                          final images = [
                            'https://picsum.photos/seed/campfire/300/400',
                            'https://picsum.photos/seed/kitchen/300/400',
                            'https://picsum.photos/seed/coffee/300/400',
                            'https://picsum.photos/seed/nature/300/400',
                          ];
                          final tags = ['Live', 'Premier', 'Live', ''];

                          return _LiveStoryCard(
                            imageUrl: images[index],
                            name: titles[index],
                            tag: tags[index],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              // Trending Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '🔥 Trending',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Popular',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ]
          ];
        },
        // --- 6. REPLACE STATIC LIST WITH BLOCBUILDER ---
        body: BlocBuilder<DiscoverBloc, DiscoverState>(
          builder: (context, state) {
            if (_searchController.text.isEmpty) {
              // Show trending posts if not searching
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 5,
                itemBuilder: (context, index) {
                  return _TrendingPostCard(index: index);
                },
              );
            }

            if (state is DiscoverLoading) {
              return const LoadingWidget(message: 'Searching...');
            }

            if (state is DiscoverError) {
              return EmptyState(
                icon: Icons.error_outline,
                title: 'Search Failed',
                message: state.message,
              );
            }

            if (state is DiscoverLoaded) {
              if (state.users.isEmpty) {
                return const EmptyState(
                  icon: Icons.person_search,
                  title: 'No Users Found',
                  message: 'Try a different name, email, or interest.',
                );
              }
              // Show search results
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: state.users.length,
                itemBuilder: (context, index) {
                  return _UserSearchResultTile(user: state.users[index]);
                },
              );
            }

            // DiscoverInitial (search bar has text but no results yet)
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

// --- (Helper widgets _LiveStoryCard and _TrendingPostCard are unchanged) ---
// ... (paste _LiveStoryCard and _TrendingPostCard here)
class _LiveStoryCard extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String tag;

  const _LiveStoryCard({
    required this.imageUrl,
    required this.name,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(imageUrl, fit: BoxFit.cover),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
              ),
            ),
          ),
          if (tag.isNotEmpty)
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: tag == 'Live' ? Colors.red : const Color(0xFF667eea),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (tag == 'Live')
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    Text(
                      tag,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            bottom: 12,
            left: 12,
            right: 12,
            child: Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendingPostCard extends StatelessWidget {
  final int index;

  const _TrendingPostCard({required this.index});

  @override
  Widget build(BuildContext context) {
    final names = [
      'Samantha Raol',
      'Jordan Chen',
      'Emma Wilson',
      'Alex Kumar',
      'Sarah Park',
    ];
    final usernames = ['@raolsmmt', '@jchen', '@emmaw', '@akumar', '@sphoto'];

    return Container(
      height: 450,
      margin: const EdgeInsets.only(bottom: 16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.network(
              'https://picsum.photos/seed/${index + 500}/400/600',
              fit: BoxFit.cover,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.6, 1.0],
                colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            right: 20,
            child: Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.red, size: 30),
                  onPressed: () {},
                ),
                const Text(
                  '12.3k',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                IconButton(
                  icon: const Icon(
                    Icons.comment_outlined,
                    color: Colors.white,
                    size: 30,
                  ),
                  onPressed: () {},
                ),
                const Text(
                  '200',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                IconButton(
                  icon: const Icon(
                    Icons.share_outlined,
                    color: Colors.white,
                    size: 30,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 100,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(
                    'https://picsum.photos/seed/${index + 1000}/200/200',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        names[index],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        usernames[index],
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
// --- 7. ADD THIS NEW HELPER WIDGET FOR RESULTS ---
class _UserSearchResultTile extends StatelessWidget {
  final UserModel user;
  const _UserSearchResultTile({required this.user});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      leading: CircleAvatar(
        radius: 24,
        backgroundImage: user.avatarUrl != null
            ? NetworkImage(user.avatarUrl!)
            : null,
        backgroundColor: Colors.grey.shade800,
        child: user.avatarUrl == null
            ? Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: const TextStyle(fontWeight: FontWeight.bold),
              )
            : null,
      ),
      title: Text(
        user.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        user.username, // This is the email from the backend
        style: TextStyle(color: Colors.grey.shade500),
      ),
      onTap: () {
        // Navigate to the user's profile page
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ModernProfilePage(userId: user.id),
          ),
        );
      },
    );
  }
}