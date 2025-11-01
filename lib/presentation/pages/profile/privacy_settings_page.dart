// lib/presentation/pages/profile/privacy_settings_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/pages/profile/widgets/settings_widgets.dart';
import 'package:flutter_application_1/presentation/pages/profile/blocked_accounts_page.dart';

class PrivacySettingsPage extends StatefulWidget {
  const PrivacySettingsPage({Key? key}) : super(key: key);

  @override
  State<PrivacySettingsPage> createState() => _PrivacySettingsPageState();
}

class _PrivacySettingsPageState extends State<PrivacySettingsPage> {
  bool _privateAccount = false;
  bool _activityStatus = true;
  String _mentionSetting = 'Everyone';

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Privacy',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SectionHeader(title: 'Account Privacy'), // <-- RENAMED
            SettingCard(
              // <-- RENAMED
              child: SwitchTile(
                // <-- RENAMED
                icon: Icons.lock_outline,
                title: 'Private Account',
                subtitle: 'Only followers can see your posts and content.',
                value: _privateAccount,
                onChanged: (val) => setState(() => _privateAccount = val),
              ),
            ),
            SectionHeader(title: 'Interactions'), // <-- RENAMED
            SettingCard(
              // <-- RENAMED
              child: Column(
                children: [
                  SettingTile(
                    // <-- RENAMED
                    icon: Icons.alternate_email,
                    title: 'Mentions',
                    subtitle: 'Control who can @mention you.',
                    trailing: _mentionSetting,
                    onTap: () {
                      // TODO: Show a bottom sheet to change this
                    },
                  ),
                  const Divider(height: 1),
                  SettingTile(
                    // <-- RENAMED
                    icon: Icons.block_outlined,
                    title: 'Blocked Accounts',
                    subtitle: 'Manage accounts you\'ve blocked.',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BlockedAccountsPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            SectionHeader(title: 'Activity'), // <-- RENAMED
            SettingCard(
              // <-- RENAMED
              child: SwitchTile(
                // <-- RENAMED
                icon: Icons.online_prediction,
                title: 'Show Activity Status',
                subtitle: 'Allow accounts to see when you\'re active.',
                value: _activityStatus,
                onChanged: (val) => setState(() => _activityStatus = val),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Reusable Widgets (We can place these in their own file later) ---
