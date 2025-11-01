// lib/presentation/pages/profile/two_factor_auth_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/pages/profile/widgets/settings_widgets.dart';

class TwoFactorAuthPage extends StatefulWidget {
  const TwoFactorAuthPage({Key? key}) : super(key: key);

  @override
  State<TwoFactorAuthPage> createState() => _TwoFactorAuthPageState();
}

class _TwoFactorAuthPageState extends State<TwoFactorAuthPage> {
  bool _is2FAEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Two-Factor Auth',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SectionHeader(title: 'Authentication'),
            SettingCard(
              child: SwitchTile(
                icon: Icons.phonelink_lock,
                title: 'Enable Two-Factor',
                subtitle: 'Add an extra layer of security.',
                value: _is2FAEnabled,
                onChanged: (val) => setState(() => _is2FAEnabled = val),
              ),
            ),
            if (_is2FAEnabled)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const SectionHeader(title: 'Setup'),
                    SettingCard(
                      child: Column(
                        children: [
                          SettingTile(
                            icon: Icons.qr_code_scanner,
                            title: 'Authenticator App',
                            subtitle: 'Scan a QR code to set up.',
                            onTap: () {
                              // TODO: Show QR code dialog
                            },
                          ),
                          const Divider(height: 1),
                          SettingTile(
                            icon: Icons.sms_outlined,
                            title: 'SMS Text Message',
                            subtitle: 'Receive codes via text message.',
                            onTap: () {
                              // TODO: Show phone number input
                            },
                          ),
                        ],
                      ),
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