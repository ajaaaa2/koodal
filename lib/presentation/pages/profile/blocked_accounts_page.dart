// lib/presentation/pages/profile/blocked_accounts_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/widgets/empty_state.dart';
import 'package:flutter_application_1/presentation/pages/profile/widgets/settings_widgets.dart';

// Mock data
class _BlockedUser {
  final String id;
  final String name;
  final String avatarSeed;
  _BlockedUser(this.id, this.name, this.avatarSeed);
}

class BlockedAccountsPage extends StatefulWidget {
  const BlockedAccountsPage({Key? key}) : super(key: key);

  @override
  State<BlockedAccountsPage> createState() => _BlockedAccountsPageState();
}

class _BlockedAccountsPageState extends State<BlockedAccountsPage> {
  // Mock list of blocked users
  final List<_BlockedUser> _blockedUsers = [
    _BlockedUser('1', 'NoisyUser123', 'noisy'),
    _BlockedUser('2', 'Spammer', 'spammer'),
  ];

  void _unblockUser(String id) {
    setState(() {
      _blockedUsers.removeWhere((user) => user.id == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('User unblocked.'),
        backgroundColor: Color(0xFF4ECDC4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Blocked Accounts',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: _blockedUsers.isEmpty
          ? const EmptyState(
              icon: Icons.person_off_outlined,
              title: 'No Blocked Users',
              message: 'When you block someone, they\'ll appear here.',
            )
          : ListView.builder(
              itemCount: _blockedUsers.length,
              itemBuilder: (context, index) {
                final user = _blockedUsers[index];
                return ListTile(
                  leading: CircleAvatar(
                    radius: 20,
                    backgroundImage: NetworkImage(
                      'https://picsum.photos/seed/${user.avatarSeed}/100/100',
                    ),
                  ),
                  title: Text(
                    user.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: OutlinedButton(
                    onPressed: () => _unblockUser(user.id),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade400,
                      side: BorderSide(color: Colors.red.shade400),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text('Unblock'),
                  ),
                );
              },
            ),
    );
  }
}