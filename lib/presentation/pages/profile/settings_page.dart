import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _dataSyncEnabled = true;
  bool _advancedOptionsEnabled = false;
  bool _activityStatusEnabled = true;
  bool _locationServicesEnabled = false;
  bool _pushNotificationsEnabled = true;
  bool _emailNotificationsEnabled = false;
  bool _soundEffectsEnabled = true;
  bool _newMessageAlertEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // App Preferences Section
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
            child: Text(
              'App Preferences',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          _SettingsTile(
            icon: Icons.palette_outlined,
            title: 'Theme',
            subtitle: 'Switch between light and dark mode',
            trailing: const Text(
              'Info',
              style: TextStyle(color: Color(0xFF6C5CE7)),
            ),
            onTap: () {},
          ),
          
          _SettingsTile(
            icon: Icons.language,
            title: 'Language',
            subtitle: 'Select your preferred language',
            trailing: const Icon(Icons.chevron_right, color: Color(0xFF9E9E9E)),
            onTap: () {},
          ),
          
          _SettingsSwitchTile(
            icon: Icons.sync,
            title: 'Data Synchronization',
            subtitle: 'Automatically sync app data across devices',
            value: _dataSyncEnabled,
            onChanged: (value) {
              setState(() {
                _dataSyncEnabled = value;
              });
            },
          ),
          
          _SettingsSwitchTile(
            icon: Icons.build_outlined,
            title: 'Show Advanced Options',
            subtitle: 'Enable additional developer settings',
            value: _advancedOptionsEnabled,
            onChanged: (value) {
              setState(() {
                _advancedOptionsEnabled = value;
              });
            },
          ),
          
          const Divider(height: 32, thickness: 8, color: Color(0xFF1A1A1A)),
          
          // Privacy Settings Section
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Text(
              'Privacy Settings',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          _SettingsTile(
            icon: Icons.visibility_outlined,
            title: 'Profile Visibility',
            subtitle: 'Control who can see your profile',
            trailing: const Icon(Icons.chevron_right, color: Color(0xFF9E9E9E)),
            onTap: () {},
          ),
          
          _SettingsSwitchTile(
            icon: Icons.online_prediction,
            title: 'Activity Status',
            subtitle: 'Display your online activity status',
            value: _activityStatusEnabled,
            onChanged: (value) {
              setState(() {
                _activityStatusEnabled = value;
              });
            },
          ),
          
          _SettingsTile(
            icon: Icons.block_outlined,
            title: 'Blocked Users',
            subtitle: 'Manage users you have blocked',
            trailing: const Icon(Icons.chevron_right, color: Color(0xFF9E9E9E)),
            onTap: () {},
          ),
          
          _SettingsSwitchTile(
            icon: Icons.location_on_outlined,
            title: 'Location Services',
            subtitle: 'Allow the app to access your location',
            value: _locationServicesEnabled,
            onChanged: (value) {
              setState(() {
                _locationServicesEnabled = value;
              });
            },
          ),
          
          const Divider(height: 32, thickness: 8, color: Color(0xFF1A1A1A)),
          
          // Notification Settings Section
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Text(
              'Notification Settings',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          _SettingsSwitchTile(
            icon: Icons.notifications_outlined,
            title: 'Push Notifications',
            subtitle: 'Receive alerts on your device',
            value: _pushNotificationsEnabled,
            onChanged: (value) {
              setState(() {
                _pushNotificationsEnabled = value;
              });
            },
          ),
          
          _SettingsSwitchTile(
            icon: Icons.email_outlined,
            title: 'Email Notifications',
            subtitle: 'Receive updates via email',
            value: _emailNotificationsEnabled,
            onChanged: (value) {
              setState(() {
                _emailNotificationsEnabled = value;
              });
            },
          ),
          
          _SettingsSwitchTile(
            icon: Icons.volume_up_outlined,
            title: 'Sound Effects',
            subtitle: 'Enable in-app sound effects',
            value: _soundEffectsEnabled,
            onChanged: (value) {
              setState(() {
                _soundEffectsEnabled = value;
              });
            },
          ),
          
          _SettingsSwitchTile(
            icon: Icons.message_outlined,
            title: 'New Message Alert',
            subtitle: 'Get notified for new chat messages',
            value: _newMessageAlertEnabled,
            onChanged: (value) {
              setState(() {
                _newMessageAlertEnabled = value;
              });
            },
          ),
          
          const Divider(height: 32, thickness: 8, color: Color(0xFF1A1A1A)),
          
          // Account Management Section
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Text(
              'Account Management',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          _SettingsTile(
            icon: Icons.lock_outlined,
            title: 'Change Password',
            subtitle: 'Update your account password',
            trailing: const Icon(Icons.chevron_right, color: Color(0xFF9E9E9E)),
            onTap: () {},
          ),
          
          _SettingsTile(
            icon: Icons.link,
            title: 'Linked Accounts',
            subtitle: 'Manage connected social accounts',
            trailing: const Icon(Icons.chevron_right, color: Color(0xFF9E9E9E)),
            onTap: () {},
          ),
          
          _SettingsTile(
            icon: Icons.remove_circle_outline,
            title: 'Deactivate Account',
            subtitle: 'Temporarily disable your Companio account',
            trailing: const Icon(Icons.chevron_right, color: Color(0xFF9E9E9E)),
            onTap: () {
              _showDeactivateDialog(context);
            },
          ),
          
          _SettingsTile(
            icon: Icons.download_outlined,
            title: 'Export Data',
            subtitle: 'Download a copy of your personal data',
            trailing: const Icon(Icons.chevron_right, color: Color(0xFF9E9E9E)),
            onTap: () {},
          ),
          
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showDeactivateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Deactivate Account'),
        content: const Text(
          'Are you sure you want to deactivate your account? You can reactivate it anytime by logging back in.',
          style: TextStyle(color: Color(0xFF9E9E9E)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Account deactivation requested')),
              );
            },
            child: const Text(
              'Deactivate',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: const Color(0xFF6C5CE7)),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF9E9E9E),
        ),
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: const Color(0xFF6C5CE7)),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF9E9E9E),
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF6C5CE7),
      ),
    );
  }
}