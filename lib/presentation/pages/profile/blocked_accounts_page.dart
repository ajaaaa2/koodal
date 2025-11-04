// lib/presentation/pages/profile/blocked_accounts_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/widgets/empty_state.dart';
// Settings_widgets import is no longer needed
// import 'package:flutter_application_1/presentation/pages/profile/widgets/settings_widgets.dart';

// --- Mock data class _BlockedUser was DELETED ---

class BlockedAccountsPage extends StatefulWidget {
  const BlockedAccountsPage({Key? key}) : super(key: key);

  @override
  State<BlockedAccountsPage> createState() => _BlockedAccountsPageState();
}

class _BlockedAccountsPageState extends State<BlockedAccountsPage> {
  // --- Mock list _blockedUsers was DELETED ---

  // --- Mock method _unblockUser was DELETED ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Blocked Accounts',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      // --- FIX: Replaced the mock list/ternary operator with a single EmptyState ---
      body: const EmptyState(
        icon: Icons.person_off_outlined,
        title: 'No Blocked Users',
        message: 'When you block someone, they\'ll appear here.',
      ),
    );
  }
}