import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/pages/chat/chat_detail_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_application_1/core/widgets/empty_state.dart';
import 'package:flutter_application_1/core/utils/formatters.dart';
import 'package:flutter_application_1/presentation/pages/chat/new_chat_page.dart';

// --- 1. ADD NEW IMPORTS ---
import 'package:flutter_application_1/core/widgets/gradient_fab.dart';
import 'package:flutter_application_1/core/utils/constants.dart';
// --- END IMPORTS ---

import '../../bloc/chat/chat_bloc.dart';
import '../../bloc/chat/chat_event.dart';
import '../../bloc/chat/chat_state.dart';

class ModernChatsPage extends StatefulWidget {
  // ... (StatefulWidget is unchanged)
  const ModernChatsPage({Key? key}) : super(key: key);

  @override
  State<ModernChatsPage> createState() => _ModernChatsPageState();
}

class _ModernChatsPageState extends State<ModernChatsPage>
    with SingleTickerProviderStateMixin {
  // ... (initState is unchanged)
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    context.read<ChatBloc>().add(LoadChatsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Modern App Bar
          SliverAppBar(
            // ... (AppBar is unchanged)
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
                      colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit, size: 20),
                ),
                onPressed: () {},
              ),
            ],
          ),

          // Search Bar
          SliverToBoxAdapter(
            child: Padding(
              // ... (Search Bar is unchanged)
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                    prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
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

          // Online Users / Stories
          SliverToBoxAdapter(
            child: Column(
              // ... (Online Users section is unchanged)
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Online Now',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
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
                  height: 90,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: 10,
                    itemBuilder: (context, index) {
                      return _OnlineUserItem(index: index);
                    },
                  ),
                ),
              ],
            ),
          ),

          // Tabs
          SliverPersistentHeader(
            // ... (Tabs section is unchanged)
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

          // --- UPDATED BLOCBUILDER ---
          BlocBuilder<ChatBloc, ChatState>(
            builder: (context, state) {
              // ... (BlocBuilder is unchanged)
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
                    onAction: () =>
                        context.read<ChatBloc>().add(LoadChatsEvent()),
                  ),
                );
              }

              if (state is ChatsLoaded) {
                if (state.chats.isEmpty) {
                  return const SliverFillRemaining(
                    child: EmptyState(
                      icon: Icons.chat_bubble_outline,
                      title: 'No Chats Yet',
                      message: 'Start a new conversation to see it here.',
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final chat = state.chats[index];
                    return _ModernChatTile(chat: chat);
                  }, childCount: state.chats.length),
                );
              }

              // Fallback
              return const SliverFillRemaining(
                child: Center(child: Text('An unknown error occurred.')),
              );
            },
          ),
        ],
      ),

      // --- 2. USE THE NEW GradientFab WIDGET ---
      floatingActionButton: GradientFab(
        onPressed: () {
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
        gradientColors: AppConstants.purpleGradient, // Use from constants
      ),
      // --- END OF REPLACEMENT ---
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}

class _OnlineUserItem extends StatelessWidget {
  // ... (Widget is unchanged)
  final int index;
  const _OnlineUserItem({required this.index});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)],
                  ),
                ),
                padding: const EdgeInsets.all(3),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      width: 2,
                    ),
                    image: DecorationImage(
                      image: NetworkImage(
                        'https://picsum.photos/seed/${index + 50}/200/200',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 14,
                  height: 14,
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
          const SizedBox(height: 4),
          SizedBox(
            width: 60,
            child: Text(
              'User $index',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModernChatTile extends StatelessWidget {
  // ... (Widget is unchanged)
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
                    ? const LinearGradient(
                        colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)],
                      )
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
                // --- USE NEW FORMATTER ---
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
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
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

  // --- _formatTimestamp function was DELETED from here ---
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  // ... (Widget is unchanged)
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