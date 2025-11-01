// lib/presentation/pages/chat/new_chat_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/pages/chat/chat_detail_page.dart';
import 'package:flutter_application_1/core/widgets/empty_state.dart';

// --- Mock Data Model ---
class _MockUser {
  final String id;
  final String name;
  final String username;
  final String avatarSeed;

  _MockUser({
    required this.id,
    required this.name,
    required this.username,
    required this.avatarSeed,
  });
}

// --- Page ---
class NewChatPage extends StatefulWidget {
  const NewChatPage({Key? key}) : super(key: key);

  @override
  State<NewChatPage> createState() => _NewChatPageState();
}

class _NewChatPageState extends State<NewChatPage> {
  final TextEditingController _searchController = TextEditingController();

  // --- Mock Data List ---
  final List<_MockUser> _allUsers = [
    _MockUser(
        id: '1',
        name: 'Alex Johnson',
        username: '@alex_j',
        avatarSeed: 'alex'),
    _MockUser(
        id: '2',
        name: 'Sarah Lee',
        username: '@sarah_lee',
        avatarSeed: 'sarah'),
    _MockUser(
        id: '3',
        name: 'Dr. Aris Thorne',
        username: '@aris_thorne',
        avatarSeed: 'aris'),
    _MockUser(
        id: '4',
        name: 'Oskar Kantee',
        username: '@oskar_k',
        avatarSeed: 'oskar'),
    _MockUser(
        id: '5',
        name: 'Elara Vance',
        username: '@elara_v',
        avatarSeed: 'elara'),
    _MockUser(
        id: '6',
        name: 'Jordan Chen',
        username: '@j_chen',
        avatarSeed: 'jordan'),
  ];

  late List<_MockUser> _filteredUsers;

  @override
  void initState() {
    super.initState();
    _filteredUsers = _allUsers;
    _searchController.addListener(_filterUsers);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterUsers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredUsers = _allUsers.where((user) {
        final nameLower = user.name.toLowerCase();
        final usernameLower = user.username.toLowerCase();
        return nameLower.contains(query) || usernameLower.contains(query);
      }).toList();
    });
  }

  void _startChatWithUser(_MockUser user) {
    // 1. First, pop this "New Chat" page
    Navigator.pop(context);

    // 2. Then, push the Chat Detail Page
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatDetailPage(
          // In a real app, you'd get or create a chatId
          chatId: 'mock_chat_id_${user.id}',
          chatName: user.name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'New Message',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Search Bar ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search for people...',
                  hintStyle: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                  prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
              ),
            ),
          ),

          // --- List Header ---
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Text(
              _searchController.text.isEmpty ? 'Suggested' : 'Search Results',
              style: TextStyle(
                color: Colors.grey.shade400,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),

          // --- User List ---
          Expanded(
            child: _filteredUsers.isEmpty
                ? const EmptyState(
                    icon: Icons.person_search,
                    title: 'No Users Found',
                    message: 'Try a different name or username.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: _filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = _filteredUsers[index];
                      return _UserSearchTile(
                        user: user,
                        onTap: () => _startChatWithUser(user),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// --- Renders a single user tile ---
class _UserSearchTile extends StatelessWidget {
  final _MockUser user;
  final VoidCallback onTap;

  const _UserSearchTile({required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        radius: 24,
        backgroundImage: NetworkImage(
          'https://picsum.photos/seed/${user.avatarSeed}/100/100',
        ),
      ),
      title: Text(
        user.name,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          user.username,
          style: TextStyle(
            color: Colors.grey.shade500,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      onTap: onTap,
      trailing: Container(
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade800, width: 1),
        ),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: const Text(
            'Message',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}