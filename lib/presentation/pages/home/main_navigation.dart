import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/presentation/pages/activities/activities_page.dart';
import 'package:flutter_application_1/presentation/pages/chat/chats_page.dart';
import 'package:flutter_application_1/presentation/pages/discover/discover_page.dart';
import 'package:flutter_application_1/presentation/pages/home/home_page.dart';
import 'package:flutter_application_1/presentation/pages/profile/profile_page.dart';
import 'package:flutter_application_1/presentation/bloc/navigation/navigation_cubit.dart';
import 'package:flutter_application_1/presentation/bloc/auth/auth_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/auth/auth_state.dart';
import 'package:flutter_application_1/presentation/pages/auth/welcome_page.dart';
import 'package:flutter_application_1/presentation/pages/post/create_post_page.dart';

class MainNavigation extends StatelessWidget {
  const MainNavigation({Key? key}) : super(key: key);

  final List<Widget> _pages = const [
    ModernHomePage(),
    DiscoverPage(),
    ModernActivitiesPage(),
    ModernChatsPage(),
    ModernProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NavigationCubit(),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, authState) {
          if (authState is AuthUnauthenticated) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const ModernWelcomePage()),
              (Route<dynamic> route) => false,
            );
          }
        },
        child: BlocBuilder<NavigationCubit, int>(
          builder: (context, currentIndex) {
            return Scaffold(
              extendBody: true,
              body: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Container(
                  key: ValueKey<int>(currentIndex),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0E0E10), Color(0xFF1C1C1E)],
                    ),
                  ),
                  child: IndexedStack(index: currentIndex, children: _pages),
                ),
              ),

              // 🔹 Modern Blurred Navigation Bar
              bottomNavigationBar: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(22),
                  topRight: Radius.circular(22),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    color: Colors.black.withOpacity(0.7),
                    child: BottomNavigationBar(
                      currentIndex: currentIndex,
                      onTap: (index) {
                        context.read<NavigationCubit>().navigateTo(index);
                      },
                      type: BottomNavigationBarType.fixed,
                      backgroundColor: Colors.transparent,
                      selectedItemColor: const Color(0xFF8B5CF6),
                      unselectedItemColor: Colors.grey.shade500,
                      selectedLabelStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      unselectedFontSize: 11,
                      elevation: 0,
                      items: const [
                        BottomNavigationBarItem(
                          icon: Icon(Icons.home_outlined),
                          activeIcon: Icon(Icons.home_rounded),
                          label: 'Home',
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.search_rounded),
                          activeIcon: Icon(Icons.search),
                          label: 'Discover',
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.calendar_today_outlined),
                          activeIcon: Icon(Icons.calendar_month),
                          label: 'Activities',
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.chat_bubble_outline_rounded),
                          activeIcon: Icon(Icons.chat_bubble_rounded),
                          label: 'Chats',
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.person_outline_rounded),
                          activeIcon: Icon(Icons.person),
                          label: 'Profile',
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 🔹 Modern Floating Action Button
              floatingActionButton: currentIndex == 0
                  ? Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF8B5CF6).withOpacity(0.6),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                        shape: BoxShape.circle,
                      ),
                      child: FloatingActionButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ModernCreatePostPage(),
                            ),
                          );
                        },
                        backgroundColor: const Color(0xFF8B5CF6),
                        child: const Icon(Icons.add_rounded, size: 32),
                      ),
                    )
                  : null,
            );
          },
        ),
      ),
    );
  }
}
