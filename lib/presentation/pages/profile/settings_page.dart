// lib/presentation/pages/profile/settings_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/bloc/auth/auth_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/auth/auth_event.dart';
import 'package:flutter_application_1/presentation/pages/profile/edit_profile_page.dart';
import 'package:flutter_application_1/presentation/pages/profile/language_settings_page.dart';
import 'package:flutter_application_1/presentation/pages/profile/security_settings_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/presentation/pages/profile/notification_preferences_page.dart';
import 'package:flutter_application_1/presentation/pages/profile/blocked_accounts_page.dart';
import 'package:flutter_application_1/presentation/pages/profile/download_data_page.dart';
import 'package:flutter_application_1/presentation/pages/profile/widgets/info_page_template.dart';
import 'package:flutter_application_1/presentation/pages/profile/delete_account_page.dart';
import 'package:flutter_application_1/presentation/pages/profile/widgets/settings_widgets.dart';
// --- ADD IMPORTS ---
import 'package:flutter_application_1/presentation/pages/profile/privacy_settings_page.dart';
import 'package:flutter_application_1/core/widgets/gradient_button.dart';
import 'package:flutter_application_1/core/utils/constants.dart';

// --- ADDED IMPORT FOR PROFILEBLOC ---
import 'package:flutter_application_1/presentation/bloc/profile/profile_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/profile/profile_state.dart';

class ModernSettingsPage extends StatefulWidget {
  // ... (Code unchanged)
  const ModernSettingsPage({Key? key}) : super(key: key);

  @override
  State<ModernSettingsPage> createState() => _ModernSettingsPageState();
}

class _ModernSettingsPageState extends State<ModernSettingsPage> {
  // ... (State variables unchanged)
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _darkMode = true;
  bool _activityStatus = true;
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Modern App Bar
          SliverAppBar(
            // ... (SliverAppBar unchanged)
            expandedHeight: 120,
            pinned: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Settings',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                  ),
                ),
              ),
            ),
          ),

          // Account Section
          // --- FIX: Corrected SliverToAdapter to SliverToBoxAdapter ---
          SliverToBoxAdapter(child: SectionHeader(title: 'Account')),
          SliverToBoxAdapter(
            child: SettingCard(
              child: Column(
                children: [
                  SettingTile(
                    icon: Icons.edit_outlined,
                    title: 'Edit Profile',
                    subtitle: 'Change your name, bio, and more',
                    onTap: () {
                      // --- THIS IS THE FIX ---
                      // Read the current state of the ProfileBloc
                      final profileState = context.read<ProfileBloc>().state;
                      if (profileState is ProfileLoaded) {
                        // If the profile is loaded, navigate to the EditProfilePage
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditProfilePage(user: profileState.user),
                          ),
                        );
                      } else {
                        // Optional: Show an error if the profile isn't loaded
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Could not load user profile. Please try again.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                      // --- END OF FIX ---
                    },
                  ),
                  const Divider(height: 1),
                  SettingTile(
                    icon: Icons.lock_outline,
                    title: 'Privacy',
                    subtitle: 'Control who can see your content',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PrivacySettingsPage(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SettingTile(
                    icon: Icons.security_outlined,
                    title: 'Security',
                    subtitle: 'Password, 2FA, and login activity',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SecuritySettingsPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Notifications Section
          // --- FIX: Corrected SliverToAdapter to SliverToBoxAdapter ---
          SliverToBoxAdapter(child: SectionHeader(title: 'Notifications')),
          SliverToBoxAdapter(
            child: SettingCard(
              child: Column(
                children: [
                  SwitchTile(
                    icon: Icons.notifications_active_outlined,
                    title: 'Push Notifications',
                    subtitle: 'Receive notifications on this device',
                    value: _pushNotifications,
                    onChanged: (val) =>
                        setState(() => _pushNotifications = val),
                  ),
                  const Divider(height: 1),
                  SwitchTile(
                    icon: Icons.email_outlined,
                    title: 'Email Notifications',
                    subtitle: 'Receive updates via email',
                    value: _emailNotifications,
                    onChanged: (val) =>
                        setState(() => _emailNotifications = val),
                  ),
                  const Divider(height: 1),
                  SettingTile(
                    icon: Icons.tune,
                    title: 'Notification Preferences',
                    subtitle: 'Customize what you want to be notified about',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const NotificationPreferencesPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Appearance Section
          // --- FIX: Corrected SliverToAdapter to SliverToBoxAdapter ---
          SliverToBoxAdapter(child: SectionHeader(title: 'Appearance')),
          SliverToBoxAdapter(
            child: SettingCard(
              child: Column(
                children: [
                  SwitchTile(
                    icon: Icons.dark_mode_outlined,
                    title: 'Dark Mode',
                    subtitle: 'Use dark theme',
                    value: _darkMode,
                    onChanged: (val) => setState(() => _darkMode = val),
                  ),
                  const Divider(height: 1),
                  SettingTile(
                    icon: Icons.language,
                    title: 'Language',
                    subtitle: 'English (US)',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LanguageSettingsPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Privacy & Activity Section
          // --- FIX: Corrected SliverToAdapter to SliverToBoxAdapter ---
          SliverToBoxAdapter(child: SectionHeader(title: 'Privacy & Activity')),
          SliverToBoxAdapter(
            child: SettingCard(
              child: Column(
                children: [
                  SwitchTile(
                    icon: Icons.online_prediction,
                    title: 'Activity Status',
                    subtitle: 'Show when you\'re active',
                    value: _activityStatus,
                    onChanged: (val) => setState(() => _activityStatus = val),
                  ),
                  const Divider(height: 1),
                  SettingTile(
                    icon: Icons.block_outlined,
                    title: 'Blocked Accounts',
                    subtitle: 'Manage blocked users',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BlockedAccountsPage(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SettingTile(
                    icon: Icons.download_outlined,
                    title: 'Download Your Data',
                    subtitle: 'Get a copy of your information',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DownloadDataPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Support Section
          // --- FIX: Corrected SliverToAdapter to SliverToBoxAdapter ---
          SliverToBoxAdapter(child: SectionHeader(title: 'Support')),
          SliverToBoxAdapter(
            child: SettingCard(
              child: Column(
                children: [
                  SettingTile(
                    icon: Icons.help_outline,
                    title: 'Help Center',
                    subtitle: 'Get help with Companio',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const InfoPageTemplate(
                            title: 'Help Center',
                            content:
                                'Lorem ipsum dolor sit amet...', // Mock text
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SettingTile(
                    icon: Icons.description_outlined,
                    title: 'Terms of Service',
                    subtitle: 'Read our terms and conditions',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const InfoPageTemplate(
                            title: 'Terms of Service',
                            content:
                                '1. You agree to these terms... \n\n2. ...', // Mock text
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SettingTile(
                    icon: Icons.policy_outlined,
                    title: 'Privacy Policy',
                    subtitle: 'How we handle your data',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const InfoPageTemplate(
                            title: 'Privacy Policy',
                            content: 'Your data is your data...', // Mock text
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Danger Zone
          // --- FIX: Corrected SliverToAdapter to SliverToBoxAdapter ---
          SliverToBoxAdapter(child: SectionHeader(title: 'Danger Zone')),
          SliverToBoxAdapter(
            child: SettingCard(
              child: Column(
                children: [
                  SettingTile(
                    icon: Icons.logout,
                    title: 'Log Out',
                    subtitle: 'Sign out of your account',
                    // titleColor: const Color(0xFFFF6B6B), // Removed as per previous step
                    onTap: () => _showLogoutDialog(),
                  ),
                  const Divider(height: 1),
                  SettingTile(
                    icon: Icons.delete_outline,
                    title: 'Delete Account',
                    subtitle: 'Permanently delete your account',
                    // titleColor: const Color(0xFFFF6B6B), // Removed as per previous step
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DeleteAccountPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // App Info
          // --- FIX: Corrected SliverToAdapter to SliverToBoxAdapter ---
          SliverToBoxAdapter(
            // ... (App info unchanged)
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    'Koodal',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Version 1.0.0',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Made with ❤️ for connecting people',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          // --- USE GRADIENTBUTTON ---
          // Here we must size it, as it's in an_Alert_Dialog
          SizedBox(
            width: 100, // Give it a specific width
            child: GradientButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<AuthBloc>().add(LogoutEvent());
              },
              gradientColors: const [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
              height: 44,
              borderRadius: 12,
              child: const Text('Log Out'),
            ),
          ),
          // --- END OF REPLACEMENT ---
        ],
      ),
    );
  }

  void _showDeleteDialog() {
    // This function isn't used anymore, but we'll update it anyway
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Account'),
        content: const Text(
          'This action cannot be undone. All your data will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          // --- USE GRADIENTBUTTON ---
          SizedBox(
            width: 100,
            child: GradientButton(
              onPressed: () {
                Navigator.pop(context);
                // Handle deletion
              },
              gradientColors: const [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
              height: 44,
              borderRadius: 12,
              child: const Text('Delete'),
            ),
          ),
          // --- END OF REPLACEMENT ---
        ],
      ),
    );
  }
}