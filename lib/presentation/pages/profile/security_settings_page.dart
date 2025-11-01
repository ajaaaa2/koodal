// lib/presentation/pages/profile/security_settings_page.dart
import 'package:flutter/material.dart';

// Import the reusable widgets from the privacy page
import 'package:flutter_application_1/presentation/pages/profile/widgets/settings_widgets.dart';
import 'change_password_page.dart';
import 'package:flutter_application_1/presentation/pages/profile/two_factor_auth_page.dart';
import 'package:flutter_application_1/presentation/pages/profile/login_activity_page.dart';

class SecuritySettingsPage extends StatelessWidget {
  const SecuritySettingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Security',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SectionHeader(title: 'Login Security'), // <-- RENAMED
            SettingCard(
              // <-- RENAMED
              child: Column(
                children: [
                  SettingTile(
                    // <-- RENAMED
                    icon: Icons.password,
                    title: 'Change Password',
                    subtitle: 'Set a new password for your account.',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ChangePasswordPage(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SwitchTile(
                    // <-- RENAMED
                    icon: Icons.phonelink_lock,
                    title: 'Two-Factor Authentication',
                    subtitle: 'Add an extra layer of security.',
                    value: false, // Mock value
                    onChanged: (val) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TwoFactorAuthPage(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SettingTile(
                    // <-- RENAMED
                    icon: Icons.login,
                    title: 'Login Activity',
                    subtitle: 'See where you\'re logged in.',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginActivityPage()
                        ),
                      );
                    },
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
