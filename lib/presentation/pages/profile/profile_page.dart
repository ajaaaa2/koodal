import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_event.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/profile/profile_bloc.dart';
import 'edit_profile_page.dart';
import 'settings_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // You should get the user's actual ID, e.g., from AuthBloc
    context.read<ProfileBloc>().add(LoadProfileEvent('user_123'));
  }

  @override
  Widget build(BuildContext context) {
    // Get theme data
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Profile', style: textTheme.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ProfileLoaded) {
            final user = state.user;
            return Column(
              children: [
                // Profile header
                Container(
                  padding: const EdgeInsets.all(24),
                  // Using surface color, gradients can be distracting
                  color: theme.colorScheme.surface,
                  child: Column(
                    children: [
                      // Profile picture
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundColor: theme.colorScheme.primary,
                            child: Text(
                              user.name.isEmpty
                                  ? '?'
                                  : user.name[0].toUpperCase(),
                              style: textTheme.displayLarge,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.edit, size: 20),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Name
                      Text(
                        user.name,
                        style: textTheme.titleLarge?.copyWith(fontSize: 24),
                      ),
                      const SizedBox(height: 4),

                      // Bio
                      Text(
                        user.bio ?? 'No bio yet',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 20),

                      // Stats
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _StatItem(
                            label: 'POSTS',
                            value: user.postsCount.toString(),
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: theme.dividerColor,
                          ),
                          _StatItem(
                            label: 'FOLLOWERS',
                            value: user.followersCount.toString(),
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: theme.dividerColor,
                          ),
                          _StatItem(
                            label: 'FOLLOWING',
                            value: user.followingCount.toString(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Edit profile button
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    EditProfilePage(user: user),
                              ),
                            ).then((_) {
                              // After returning from edit, reload profile
                              context.read<ProfileBloc>().add(
                                LoadProfileEvent('user_123'),
                              );
                            });
                          },
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit Profile'),
                          // Use theme style
                          style: OutlinedButton.styleFrom(
                            foregroundColor: textTheme.bodyLarge?.color,
                            side: BorderSide(color: theme.colorScheme.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Tabs
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: theme.dividerColor, width: 1),
                    ),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicatorColor: theme.colorScheme.primary,
                    labelColor: theme.colorScheme.primary,
                    unselectedLabelColor: textTheme.bodyMedium?.color,
                    tabs: const [
                      Tab(text: 'Posts'),
                      Tab(text: 'Stories'),
                      Tab(text: 'Activities'),
                    ],
                  ),
                ),

                // Tab content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // Posts grid
                      GridView.builder(
                        padding: const EdgeInsets.all(2),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 2,
                              mainAxisSpacing: 2,
                            ),
                        itemCount: 12,
                        itemBuilder: (context, index) {
                          return Container(
                            color: theme.colorScheme.surface,
                            child: Center(
                              child: Icon(
                                Icons.image,
                                size: 48,
                                color: theme.colorScheme.primary.withOpacity(
                                  0.5,
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      // Stories
                      Center(
                        child: Text(
                          'No stories yet',
                          style: textTheme.bodyMedium,
                        ),
                      ),

                      // Activities
                      ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: 4,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.background,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.event,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        index == 0
                                            ? 'Mountain Peaks & Serenity'
                                            : index == 1
                                            ? 'Urban Glow at Midnight'
                                            : index == 2
                                            ? 'Whispers of the Forest'
                                            : 'Golden Hour by the Sea',
                                        style: textTheme.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'An unforgettable journey through the...',
                                        style: textTheme.bodyMedium,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.favorite,
                                            size: 14,
                                            color: textTheme.labelSmall?.color,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${120 + index * 30}',
                                            style: textTheme.labelSmall,
                                          ),
                                          const SizedBox(width: 12),
                                          Icon(
                                            Icons.comment,
                                            size: 14,
                                            color: textTheme.labelSmall?.color,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${34 + index * 6}',
                                            style: textTheme.labelSmall,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          } else if (state is ProfileError) {
            return Center(child: Text(state.message));
          }
          return Center(
            child: Text('No profile data', style: textTheme.bodyMedium),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    // Use theme
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Text(value, style: textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(label, style: textTheme.labelSmall),
      ],
    );
  }
}
