// lib/presentation/pages/discover/discover_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/core/widgets/empty_state.dart';
import 'package:flutter_application_1/core/widgets/loading_widget.dart';
import 'package:flutter_application_1/data/models/user_model.dart';
import 'package:flutter_application_1/presentation/bloc/discover/discover_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/discover/discover_event.dart';
import 'package:flutter_application_1/presentation/bloc/discover/discover_state.dart';
import 'package:flutter_application_1/presentation/pages/notifications/notifications_page.dart';
import 'package:flutter_application_1/presentation/pages/profile/profile_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/core/utils/constants.dart';

// --- 1. ADD NOTIFICATION BLOC IMPORTS ---
import 'package:flutter_application_1/presentation/bloc/notification/notification_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/notification/notification_state.dart';
// -------------------------------------

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({Key? key}) : super(key: key);

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    // Cancel previous timer
    _debounceTimer?.cancel();
    
    // Debounce search by 300ms
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      context.read<DiscoverBloc>().add(SearchUsersEvent(_searchController.text));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // Modern App Bar
            SliverAppBar(
              floating: true,
              snap: true,
              backgroundColor: theme.scaffoldBackgroundColor,
              elevation: 0,
              title: const Text(
                'Discover',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              actions: [
                // --- 2. REPLACE HARDCODED STACK WITH BLOCBUILDER ---
                BlocBuilder<NotificationBloc, NotificationState>(
                  builder: (context, state) {
                    int notificationCount = 0;
                    if (state is NotificationsLoaded) {
                      // We can add logic here to count *unread* notifications
                      // For now, we'll use the total length
                      notificationCount = state.notifications.length;
                    }

                    return IconButton(
                      icon: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(Icons.notifications_outlined, size: 28),
                          if (notificationCount > 0)
                            Positioned(
                              right: -4,
                              top: -2,
                              child: Container(
                                padding: const EdgeInsets.all(
                                  AppConstants.smallPadding / 2,
                                ), // 4
                                decoration: BoxDecoration(
                                  color: AppConstants.pinkGradient[1], // Red color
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
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NotificationsPage(),
                          ),
                        );
                      },
                    );
                  },
                ),
                // --- END OF FIX ---
              ],
            ),

            // Search Bar with Clear Button
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 8, 16.0, 16.0),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(25),
                    border: _searchFocusNode.hasFocus
                        ? Border.all(
                            color: AppConstants.purpleGradient[0],
                            width: 2,
                          )
                        : null,
                  ),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    decoration: InputDecoration(
                      hintText: 'Search people, interests...',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: _searchFocusNode.hasFocus
                            ? AppConstants.purpleGradient[0]
                            : Colors.grey.shade600,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.close,
                                color: Colors.grey.shade600,
                              ),
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                _searchController.clear();
                                _searchFocusNode.unfocus();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                    onChanged: (_) => setState(() {}), // Rebuild for clear button
                  ),
                ),
              ),
            ),
          ];
        },
        
        // Body - Search Results or Trending Posts
        body: BlocBuilder<DiscoverBloc, DiscoverState>(
          builder: (context, state) {
            
            // Search states
            if (state is DiscoverLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (state is DiscoverError) {
              return EmptyState(
                icon: Icons.error_outline,
                title: 'Search Failed',
                message: state.message,
                actionLabel: 'Try Again',
                onAction: () {
                  context.read<DiscoverBloc>().add(
                    SearchUsersEvent(_searchController.text),
                  );
                },
              );
            }

            if (state is DiscoverLoaded) {
              if (state.users.isEmpty) {
                // Show this only if the user has actually typed something
                if (_searchController.text.isNotEmpty) {
                  return EmptyState(
                    icon: Icons.person_search,
                    title: 'No Users Found',
                    message: 'Try searching by name, email, or interests.\nExample: "John" or "gaming"',
                    actionLabel: 'Clear Search',
                    onAction: () {
                      HapticFeedback.selectionClick();
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                    },
                  );
                } else {
                  // This is the new "initial" state when the search is empty
                  return _buildSearchHint();
                }
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<DiscoverBloc>().add(
                    SearchUsersEvent(_searchController.text),
                  );
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: state.users.length,
                  itemBuilder: (context, index) {
                    return _UserSearchResultTile(user: state.users[index]);
                  },
                ),
              );
            }

            // Initial state with search hint
            return _buildSearchHint();
          },
        ),
      ),
    );
  }

  // Helper widget for the initial search hint
  Widget _buildSearchHint() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 80,
              color: Colors.grey.shade700,
            ),
            const SizedBox(height: 16),
            Text(
              'Start typing to search',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Find people by name, email, or interests',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===================================================================
//  HELPER WIDGETS
// ===================================================================

class _UserSearchResultTile extends StatelessWidget {
  final UserModel user;
  const _UserSearchResultTile({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 24,
          backgroundImage: user.avatarUrl != null && user.avatarUrl!.isNotEmpty
              ? NetworkImage(user.avatarUrl!)
              : null,
          backgroundColor: Colors.grey.shade800,
          child: user.avatarUrl == null || user.avatarUrl!.isEmpty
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
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              user.username,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            ),
            if (user.interests.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                user.interests.take(2).join(', '),
                style: TextStyle(
                  color: AppConstants.purpleGradient[0],
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
        trailing: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: AppConstants.purpleGradient,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: TextButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ModernProfilePage(userId: user.id),
                ),
              );
            },
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'View',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ),
        onTap: () {
          HapticFeedback.selectionClick();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ModernProfilePage(userId: user.id),
            ),
          );
        },
      ),
    );
  }
}