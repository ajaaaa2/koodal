import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/bloc/auth/auth_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/auth/auth_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ModernSettingsPage extends StatefulWidget {
  const ModernSettingsPage({Key? key}) : super(key: key);

  @override
  State<ModernSettingsPage> createState() => _ModernSettingsPageState();
}

class _ModernSettingsPageState extends State<ModernSettingsPage> {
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
          SliverToBoxAdapter(
            child: _SectionHeader(
              icon: Icons.person_outline,
              title: 'Account',
              color: const Color(0xFF667eea),
            ),
          ),
          SliverToBoxAdapter(
            child: _SettingCard(
              child: Column(
                children: [
                  _SettingTile(
                    icon: Icons.edit_outlined,
                    title: 'Edit Profile',
                    subtitle: 'Change your name, bio, and more',
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  _SettingTile(
                    icon: Icons.lock_outline,
                    title: 'Privacy',
                    subtitle: 'Control who can see your content',
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  _SettingTile(
                    icon: Icons.security_outlined,
                    title: 'Security',
                    subtitle: 'Password, 2FA, and login activity',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),

          // Notifications Section
          SliverToBoxAdapter(
            child: _SectionHeader(
              icon: Icons.notifications_outlined,
              title: 'Notifications',
              color: const Color(0xFFFF6B6B),
            ),
          ),
          SliverToBoxAdapter(
            child: _SettingCard(
              child: Column(
                children: [
                  _SwitchTile(
                    icon: Icons.notifications_active_outlined,
                    title: 'Push Notifications',
                    subtitle: 'Receive notifications on this device',
                    value: _pushNotifications,
                    onChanged: (val) =>
                        setState(() => _pushNotifications = val),
                  ),
                  const Divider(height: 1),
                  _SwitchTile(
                    icon: Icons.email_outlined,
                    title: 'Email Notifications',
                    subtitle: 'Receive updates via email',
                    value: _emailNotifications,
                    onChanged: (val) =>
                        setState(() => _emailNotifications = val),
                  ),
                  const Divider(height: 1),
                  _SettingTile(
                    icon: Icons.tune,
                    title: 'Notification Preferences',
                    subtitle: 'Customize what you want to be notified about',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),

          // Appearance Section
          SliverToBoxAdapter(
            child: _SectionHeader(
              icon: Icons.palette_outlined,
              title: 'Appearance',
              color: const Color(0xFF4ECDC4),
            ),
          ),
          SliverToBoxAdapter(
            child: _SettingCard(
              child: Column(
                children: [
                  _SwitchTile(
                    icon: Icons.dark_mode_outlined,
                    title: 'Dark Mode',
                    subtitle: 'Use dark theme',
                    value: _darkMode,
                    onChanged: (val) => setState(() => _darkMode = val),
                  ),
                  const Divider(height: 1),
                  _SettingTile(
                    icon: Icons.language,
                    title: 'Language',
                    subtitle: 'English (US)',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),

          // Privacy & Activity Section
          SliverToBoxAdapter(
            child: _SectionHeader(
              icon: Icons.shield_outlined,
              title: 'Privacy & Activity',
              color: const Color(0xFFf093fb),
            ),
          ),
          SliverToBoxAdapter(
            child: _SettingCard(
              child: Column(
                children: [
                  _SwitchTile(
                    icon: Icons.online_prediction,
                    title: 'Activity Status',
                    subtitle: 'Show when you\'re active',
                    value: _activityStatus,
                    onChanged: (val) => setState(() => _activityStatus = val),
                  ),
                  const Divider(height: 1),
                  _SettingTile(
                    icon: Icons.block_outlined,
                    title: 'Blocked Accounts',
                    subtitle: 'Manage blocked users',
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  _SettingTile(
                    icon: Icons.download_outlined,
                    title: 'Download Your Data',
                    subtitle: 'Get a copy of your information',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),

          // Support Section
          SliverToBoxAdapter(
            child: _SectionHeader(
              icon: Icons.help_outline,
              title: 'Support',
              color: const Color(0xFF667eea),
            ),
          ),
          SliverToBoxAdapter(
            child: _SettingCard(
              child: Column(
                children: [
                  _SettingTile(
                    icon: Icons.help_outline,
                    title: 'Help Center',
                    subtitle: 'Get help with Companio',
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  _SettingTile(
                    icon: Icons.description_outlined,
                    title: 'Terms of Service',
                    subtitle: 'Read our terms and conditions',
                    onTap: () {},
                  ),
                  const Divider(height: 1),
                  _SettingTile(
                    icon: Icons.policy_outlined,
                    title: 'Privacy Policy',
                    subtitle: 'How we handle your data',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),

          // Danger Zone
          SliverToBoxAdapter(
            child: _SectionHeader(
              icon: Icons.warning_outlined,
              title: 'Danger Zone',
              color: const Color(0xFFFF6B6B),
            ),
          ),
          SliverToBoxAdapter(
            child: _SettingCard(
              child: Column(
                children: [
                  _SettingTile(
                    icon: Icons.logout,
                    title: 'Log Out',
                    subtitle: 'Sign out of your account',
                    titleColor: const Color(0xFFFF6B6B),
                    onTap: () => _showLogoutDialog(),
                  ),
                  const Divider(height: 1),
                  _SettingTile(
                    icon: Icons.delete_outline,
                    title: 'Delete Account',
                    subtitle: 'Permanently delete your account',
                    titleColor: const Color(0xFFFF6B6B),
                    onTap: () => _showDeleteDialog(),
                  ),
                ],
              ),
            ),
          ),

          // App Info
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    'Companio',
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
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<AuthBloc>().add(LogoutEvent());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
              ),
              child: const Text('Log Out'),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog() {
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
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // Handle deletion
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
              ),
              child: const Text('Delete'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final Widget child;

  const _SettingCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? titleColor;
  final VoidCallback onTap;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.titleColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF121212),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: titleColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
      ),
      trailing: Icon(Icons.chevron_right, color: Colors.grey.shade600),
      onTap: onTap,
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF121212),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF667eea),
      ),
    );
  }
}
