// lib/presentation/pages/chat/chats_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/presentation/pages/chat/chat_detail_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_application_1/core/widgets/empty_state.dart';
import 'package:flutter_application_1/core/utils/formatters.dart';
import 'package:flutter_application_1/presentation/pages/chat/new_chat_page.dart';
import 'package:flutter_application_1/core/widgets/gradient_fab.dart';
import 'package:flutter_application_1/core/utils/constants.dart';
import 'package:flutter_application_1/presentation/bloc/navigation/navigation_cubit.dart';

import '../../bloc/chat/chat_bloc.dart';
import '../../bloc/chat/chat_event.dart';
import '../../bloc/chat/chat_state.dart';

class ModernChatsPage extends StatefulWidget {
  const ModernChatsPage({Key? key}) : super(key: key);

  @override
  State<ModernChatsPage> createState() => _ModernChatsPageState();
}

class _ModernChatsPageState extends State<ModernChatsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    context.read<ChatBloc>().add(LoadChatsEvent());
  }

  Future<void> _refreshChats() async {
    context.read<ChatBloc>().add(LoadChatsEvent());
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        final bool showErrorState = state is ChatError;
        return Scaffold(
          body: RefreshIndicator(
            onRefresh: _refreshChats,
            child: CustomScrollView(
              slivers: [
                // Modern App Bar
                SliverAppBar(
                  floating: true,
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  elevation: 0,
                  title: const Text(
                    'Messages',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: AppConstants.purpleGradient,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit, size: 20),
                      ),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            fullscreenDialog: true,
                            builder: (context) => const NewChatPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                // Search Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search messages...',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Colors.grey.shade600,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: Icon(
                                    Icons.close,
                                    color: Colors.grey.shade600,
                                  ),
                                  onPressed: () {
                                    HapticFeedback.selectionClick();
                                    setState(() {
                                      _searchController.clear();
                                    });
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                        ),
                        onChanged: (value) => setState(() {}),
                      ),
                    ),
                  ),
                ),

                // ---
                // --- MOCK DATA FIX: The "Online Users / Stories" SliverToBoxAdapter ---
                // --- has been DELETED. ---
                // ---

                // Tabs
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _StickyTabBarDelegate(
                    TabBar(
                      controller: _tabController,
                      indicatorColor: const Color(0xFF6C5CE7),
                      indicatorWeight: 3,
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.grey.shade600,
                      labelStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                      tabs: const [
                        Tab(text: 'All'),
                        Tab(text: 'Unread'),
                        Tab(text: 'Groups'),
                      ],
                    ),
                  ),
                ),

                // Chat List
                BlocBuilder<ChatBloc, ChatState>(
                  builder: (context, state) {
                    if (state is ChatLoading || state is ChatInitial) {
                      return const SliverFillRemaining(
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (state is ChatError) {
                      return SliverFillRemaining(
                        child: EmptyState(
                          icon: Icons.error_outline,
                          title: 'Could Not Load Chats',
                          message: state.message,
                          actionLabel: 'Try Again',
                          onAction: () {
                            HapticFeedback.mediumImpact();
                            context.read<ChatBloc>().add(LoadChatsEvent());
                          },
                        ),
                      );
                    }

                    if (state is ChatsLoaded) {
                      final chats = state.chats;

                      // Filter chats based on search
                      final filteredChats = _searchController.text.isEmpty
                          ? chats
                          : chats.where((chat) {
                              final query = _searchController.text
                                  .toLowerCase();
                              return chat.name.toLowerCase().contains(query) ||
                                  (chat.lastMessage?.toLowerCase().contains(
                                        query,
                                      ) ??
                                      false);
                            }).toList();

                      if (filteredChats.isEmpty) {
                        return SliverFillRemaining(
                          child: EmptyState(
                            icon: _searchController.text.isEmpty
                                ? Icons.chat_bubble_outline
                                : Icons.search_off,
                            title: _searchController.text.isEmpty
                                ? 'No Chats Yet'
                                : 'No Results Found',
                            message: _searchController.text.isEmpty
                                ? 'Start a new conversation to see it here.'
                                : 'Try searching with different keywords.',
                            actionLabel: _searchController.text.isEmpty
                                ? 'Find People'
                                : 'Clear Search',
                            onAction: () {
                              HapticFeedback.mediumImpact();
                              if (_searchController.text.isEmpty) {
                                // Navigate to Discover page
                                context.read<NavigationCubit>().navigateTo(1);
                              } else {
                                _searchController.clear();
                                setState(() {});
                              }
                            },
                          ),
                        );
                      }

                      return SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final chat = filteredChats[index];
                          return _ModernChatTile(chat: chat);
                        }, childCount: filteredChats.length),
                      );
                    }

                    return const SliverFillRemaining(
                      child: Center(child: Text('An unknown error occurred.')),
                    );
                  },
                ),
              ],
            ),
          ),

          floatingActionButton:
              showErrorState // Check the state
              ? null
              : GradientFab(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        fullscreenDialog: true,
                        builder: (context) => const NewChatPage(),
                      ),
                    );
                  },
                  icon: Icons.chat_bubble,
                  label: 'New Chat',
                  gradientColors: AppConstants.purpleGradient,
                ),
        );
      },
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}

// ===================================================================
//  HELPER WIDGETS
// ===================================================================

// ---
// --- MOCK DATA FIX: The _OnlineUserItem widget was DELETED.
// ---

class _ModernChatTile extends StatelessWidget {
  final dynamic chat;
  const _ModernChatTile({required this.chat});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: chat.unreadCount > 0
            ? const Color(0xFF1E1E1E)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Stack(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: chat.isOnline
                    ? const LinearGradient(colors: AppConstants.tealGradient)
                    : null,
                color: chat.isOnline ? null : const Color(0xFF2D2D2D),
              ),
              padding: const EdgeInsets.all(2),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).scaffoldBackgroundColor,
                ),
                padding: const EdgeInsets.all(2),
                child: CircleAvatar(
                  backgroundImage: chat.avatarUrl != null
                      ? NetworkImage(chat.avatarUrl!)
                      : null,
                  backgroundColor: const Color(0xFF2D2D2D),
                  child: chat.avatarUrl == null
                      ? Text(
                          chat.name[0].toUpperCase(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        )
                      : null,
                ),
              ),
            ),
            if (chat.isOnline)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4ECDC4),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                chat.name,
                style: TextStyle(
                  fontWeight: chat.unreadCount > 0
                      ? FontWeight.w700
                      : FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
            if (chat.timestamp != null)
              Text(
                Formatters.formatChatTimestamp(chat.timestamp!),
                style: TextStyle(
                  color: chat.unreadCount > 0
                      ? const Color(0xFF6C5CE7)
                      : Colors.grey.shade600,
                  fontSize: 12,
                  fontWeight: chat.unreadCount > 0
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              if (chat.isMuted)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.volume_off,
                    size: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              Expanded(
                child: Text(
                  chat.lastMessage ?? 'No messages',
                  style: TextStyle(
                    color: chat.unreadCount > 0
                        ? Colors.grey.shade400
                        : Colors.grey.shade600,
                    fontSize: 14,
                    fontWeight: chat.unreadCount > 0
                        ? FontWeight.w500
                        : FontWeight.normal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        trailing: chat.unreadCount > 0
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: AppConstants.purpleGradient,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  chat.unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : null,
        onTap: () {
          HapticFeedback.selectionClick();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  ChatDetailPage(chatId: chat.id, chatName: chat.name),
            ),
          );
        },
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
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) => false;
}
