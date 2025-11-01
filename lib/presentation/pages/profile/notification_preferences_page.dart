// lib/presentation/pages/profile/notification_preferences_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/pages/profile/widgets/settings_widgets.dart';

class NotificationPreferencesPage extends StatefulWidget {
  const NotificationPreferencesPage({Key? key}) : super(key: key);

  @override
  State<NotificationPreferencesPage> createState() =>
      _NotificationPreferencesPageState();
}

class _NotificationPreferencesPageState
    extends State<NotificationPreferencesPage> {
  bool _likes = true;
  bool _comments = true;
  bool _follows = true;
  bool _mentions = true;
  bool _eventInvites = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SectionHeader(title: 'Push Notifications'),
            SettingCard(
              child: Column(
                children: [
                  SwitchTile(
                    icon: Icons.favorite_border,
                    title: 'Likes',
                    subtitle: 'When someone likes your post',
                    value: _likes,
                    onChanged: (val) => setState(() => _likes = val),
                  ),
                  const Divider(height: 1),
                  SwitchTile(
                    icon: Icons.chat_bubble_outline,
                    title: 'Comments',
                    subtitle: 'When someone comments on your post',
                    value: _comments,
                    onChanged: (val) => setState(() => _comments = val),
                  ),
                  const Divider(height: 1),
                  SwitchTile(
                    icon: Icons.person_add_outlined,
                    title: 'New Followers',
                    subtitle: 'When someone starts following you',
                    value: _follows,
                    onChanged: (val) => setState(() => _follows = val),
                  ),
                  const Divider(height: 1),
                  SwitchTile(
                    icon: Icons.alternate_email,
                    title: 'Mentions',
                    subtitle: 'When someone mentions you',
                    value: _mentions,
                    onChanged: (val) => setState(() => _mentions = val),
                  ),
                  const Divider(height: 1),
                  SwitchTile(
                    icon: Icons.event_outlined,
                    title: 'Event Invites',
                    subtitle: 'When you are invited to an event',
                    value: _eventInvites,
                    onChanged: (val) => setState(() => _eventInvites = val),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}