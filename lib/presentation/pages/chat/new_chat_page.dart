// lib/presentation/pages/chat/new_chat_page.dart

import 'dart:async'; // Added
import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/pages/chat/chat_detail_page.dart';
import 'package:flutter_application_1/core/widgets/empty_state.dart';

// --- ADDED IMPORTS ---
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/discover/discover_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/discover/discover_event.dart';
import 'package:flutter_application_1/presentation/bloc/discover/discover_state.dart';
import 'package:flutter_application_1/data/models/user_model.dart';
// ---------------------

// --- Mock Data Model (_MockUser) was DELETED ---

// --- Page ---
class NewChatPage extends StatefulWidget {
  const NewChatPage({Key? key}) : super(key: key);

  @override
  State<NewChatPage> createState() => _NewChatPageState();
}

class _NewChatPageState extends State<NewChatPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer; // Added for debouncing

  // --- Mock Data List (_allUsers) was DELETED ---

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    // Clear any previous search results
    context.read<DiscoverBloc>().add(const SearchUsersEvent('')); 
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounceTimer?.cancel(); // Added
    super.dispose();
  }

  // --- RENAMED and UPDATED to use DiscoverBloc ---
  void _onSearchChanged() {
    // Cancel previous timer
    _debounceTimer?.cancel();
    
    // Debounce search by 300ms
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      context.read<DiscoverBloc>().add(SearchUsersEvent(_searchController.text));
    });
  }

  // --- UPDATED to use UserModel ---
  void _startChatWithUser(UserModel user) {
    // 1. First, pop this "New Chat" page
    Navigator.pop(context);

    // 2. Then, push the Chat Detail Page
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatDetailPage(
          // Use the real user ID
          chatId: user.id,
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
          // --- Search Bar (Unchanged) ---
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
              'Search Results', // Changed
              style: TextStyle(
                color: Colors.grey.shade400,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),

          // --- User List (Now uses BlocBuilder) ---
          Expanded(
            child: BlocBuilder<DiscoverBloc, DiscoverState>(
              builder: (context, state) {
                if (state is DiscoverLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is DiscoverError) {
                  return EmptyState(
                    icon: Icons.error_outline,
                    title: 'Search Failed',
                    message: state.message,
                  );
                }

                if (state is DiscoverLoaded) {
                  if (state.users.isEmpty) {
                    return const EmptyState(
                      icon: Icons.person_search,
                      title: 'No Users Found',
                      message: 'Try a different name or username.',
                    );
                  }
                  
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: state.users.length,
                    itemBuilder: (context, index) {
                      final user = state.users[index];
                      return _UserSearchTile(
                        user: user,
                        onTap: () => _startChatWithUser(user),
                      );
                    },
                  );
                }

                // Initial state
                return const EmptyState(
                  icon: Icons.search,
                  title: 'Search for People',
                  message: 'Find your friends by name or username.',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --- Renders a single user tile (UPDATED to use UserModel) ---
class _UserSearchTile extends StatelessWidget {
  final UserModel user;
  final VoidCallback onTap;

  const _UserSearchTile({required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        radius: 24,
        backgroundImage: user.avatarUrl != null && user.avatarUrl!.isNotEmpty
            ? NetworkImage(user.avatarUrl!)
            : null,
        backgroundColor: Colors.grey.shade800,
        child: user.avatarUrl == null || user.avatarUrl!.isEmpty
            ? Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: const TextStyle(fontWeight: FontWeight.bold),
              )
            : null,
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