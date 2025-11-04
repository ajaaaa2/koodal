// lib/presentation/pages/profile/login_activity_page.dart
import 'package:flutter/material.dart';
// --- Import EmptyState ---
import 'package:flutter_application_1/core/widgets/empty_state.dart';
// Settings_widgets import is no longer needed
// import 'package:flutter_application_1/presentation/pages/profile/widgets/settings_widgets.dart';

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
      // --- FIX: Replaced the mock SingleChildScrollView with an EmptyState ---
      body: const EmptyState(
        icon: Icons.history_toggle_off,
        title: 'Feature Not Available',
        message: 'Login activity tracking is not yet enabled in the app.',
      ),
    );
  }
}

// --- Mock widget _SessionTile was DELETED ---