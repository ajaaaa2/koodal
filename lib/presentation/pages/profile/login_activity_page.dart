// lib/presentation/pages/profile/login_activity_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/pages/profile/widgets/settings_widgets.dart';

class LoginActivityPage extends StatelessWidget {
  const LoginActivityPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Login Activity',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SectionHeader(title: 'Current Session'),
            SettingCard(
              child: ListTile(
                leading: Icon(Icons.phone_android, color: Colors.green.shade400),
                title: const Text(
                  'Pixel 8 Pro (This Device)',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('New Delhi, IN • Active Now'),
              ),
            ),
            const SectionHeader(title: 'Other Sessions'),
            SettingCard(
              child: Column(
                children: [
                  _SessionTile(
                    icon: Icons.desktop_windows,
                    device: 'Windows 11 PC',
                    location: 'Mumbai, IN • 2 hours ago',
                  ),
                  _SessionTile(
                    icon: Icons.tablet_mac,
                    device: 'iPad Air',
                    location: 'Goa, IN • 1 day ago',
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

class _SessionTile extends StatelessWidget {
  final IconData icon;
  final String device;
  final String location;

  const _SessionTile({
    required this.icon,
    required this.device,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey.shade400),
      title: Text(device, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(location, style: TextStyle(color: Colors.grey.shade500)),
      trailing: TextButton(
        onPressed: () {
          // Mock logout
        },
        child: const Text('Log Out'),
      ),
    );
  }
}