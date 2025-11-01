// lib/presentation/pages/notifications/notifications_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/core/widgets/empty_state.dart';
import 'package:flutter_application_1/core/widgets/loading_widget.dart';

import 'package:flutter_application_1/data/models/notification_model.dart';
import 'package:flutter_application_1/presentation/bloc/notification/notification_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/notification/notification_event.dart';
import 'package:flutter_application_1/presentation/bloc/notification/notification_state.dart';
import 'package:flutter_application_1/core/utils/formatters.dart';

// --- Page ---
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // --- This line is correct and loads from the BLoC ---
    context.read<NotificationBloc>().add(LoadNotificationsEvent());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              floating: true,
              pinned: true,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              elevation: 0,
              title: const Text(
                'Notifications',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
              bottom: TabBar(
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
                  Tab(text: 'Mentions'),
                ],
              ),
            ),
          ];
        },

        // --- WRAPPED TabBarView in BlocBuilder ---
        body: BlocBuilder<NotificationBloc, NotificationState>(
          builder: (context, state) {
            // --- Handle Loading State ---
            if (state is NotificationLoading || state is NotificationInitial) {
              return const LoadingWidget(message: 'Loading notifications...');
            }

            // --- Handle Error State ---
            if (state is NotificationError) {
              return EmptyState(
                icon: Icons.error_outline,
                title: 'Something Went Wrong',
                message: state.message,
                actionLabel: 'Try Again',
                onAction: () {
                  context.read<NotificationBloc>().add(
                    LoadNotificationsEvent(),
                  );
                },
              );
            }

            // --- Handle Loaded State ---
            if (state is NotificationsLoaded) {
              final allNotifications = state.notifications;
              final mentions = allNotifications
                  .where((n) => n.type == NotificationType.mention)
                  .toList();

              return TabBarView(
                controller: _tabController,
                children: [
                  // --- "All" Tab ---
                  _NotificationList(notifications: allNotifications),

                  // --- "Mentions" Tab ---
                  mentions.isEmpty
                      ? const EmptyState(
                          icon: Icons.alternate_email,
                          title: 'No Mentions',
                          message:
                              'When someone mentions you, you\'ll see it here.',
                        )
                      : _NotificationList(notifications: mentions),
                ],
              );
            }

            // Fallback
            return const Center(child: Text('No notifications.'));
          },
        ),
      ),
    );
  }
}

// --- Renders the list of notifications ---
class _NotificationList extends StatelessWidget {
  final List<NotificationModel> notifications;
  const _NotificationList({required this.notifications});

  @override
  Widget build(BuildContext context) {
    // --- Filter out unknown types just in case ---
    final validNotifications = notifications
        .where((n) => n.type != NotificationType.unknown)
        .toList();

    if (validNotifications.isEmpty) {
      return const EmptyState(
        icon: Icons.notifications_off_outlined,
        title: 'All Clear!',
        message: 'You don\'t have any notifications right now.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: validNotifications.length,
      itemBuilder: (context, index) {
        final notif = validNotifications[index];
        return _NotificationTile(notification: notif);
      },
    );
  }
}

// --- Renders a single notification tile ---
class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  const _NotificationTile({required this.notification});

  IconData _getIcon() {
    switch (notification.type) {
      case NotificationType.follow:
        return Icons.person_add;
      case NotificationType.like:
        return Icons.favorite;
      case NotificationType.comment:
        return Icons.chat_bubble;
      case NotificationType.mention:
        return Icons.alternate_email;
      // --- 1. UPDATE THIS CASE ---
      case NotificationType.event_join:
        return Icons.calendar_today_outlined;
      // --- 2. UPDATE THIS CASE ---
      case NotificationType.unknown:
        return Icons.notifications_none;
    }
  }

  Color _getIconColor() {
    switch (notification.type) {
      case NotificationType.follow:
        return const Color(0xFF667eea);
      case NotificationType.like:
        return const Color(0xFFFF6B6B);
      case NotificationType.comment:
        return const Color(0xFF4ECDC4);
      case NotificationType.mention:
        return const Color(0xFFf093fb);
      // --- 3. ADD THIS CASE ---
      case NotificationType.event_join:
        return const Color(0xFF4ECDC4); // Use teal like comments
      // --- 4. ADD THIS CASE ---
      case NotificationType.unknown:
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    // This entire build method is unchanged
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF1E1E1E), width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 22,
                // --- FIX: Check if avatarSeed is a URL or a seed ---
                backgroundImage: (notification.avatarSeed.startsWith('http'))
                    ? NetworkImage(notification.avatarSeed)
                    : NetworkImage(
                        'https://picsum.photos/seed/${notification.avatarSeed}/100/100',
                      ),
              ),
              Positioned(
                bottom: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: _getIconColor(),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      width: 2,
                    ),
                  ),
                  child: Icon(_getIcon(), size: 14, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      color: Colors.grey.shade300,
                      fontSize: 14,
                      height: 1.5,
                    ),
                    children: [
                      TextSpan(
                        text: '${notification.username} ',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      TextSpan(text: notification.content),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  Formatters.formatNotificationTimestamp(
                    notification.timestamp,
                  ),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (notification.type == NotificationType.follow)
            Container(
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: ElevatedButton(
                onPressed: () {
                  // TODO: Add follow-back logic
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text(
                  'Follow',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          else if (notification.postPreviewSeed != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                'https://picsum.photos/seed/${notification.postPreviewSeed}/100/100',
                width: 44,
                height: 44,
                fit: BoxFit.cover,
              ),
            ),
        ],
      ),
    );
  }
}
