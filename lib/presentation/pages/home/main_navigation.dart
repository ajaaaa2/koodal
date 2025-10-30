import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/pages/activities/activities_page.dart';
import 'package:flutter_application_1/presentation/pages/chat/chats_page.dart';
import 'package:flutter_application_1/presentation/pages/discover/discover_page.dart';
import 'package:flutter_application_1/presentation/pages/home/home_page.dart';
import 'package:flutter_application_1/presentation/pages/profile/profile_page.dart';
// ** 1. ADD IMPORTS **
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/navigation/navigation_cubit.dart';
// ... other imports
import 'package:flutter_application_1/presentation/bloc/auth/auth_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/auth/auth_state.dart';
import 'package:flutter_application_1/presentation/pages/auth/welcome_page.dart';
import 'package:flutter_application_1/presentation/pages/post/create_post_page.dart';
// ... other page imports

class MainNavigation extends StatelessWidget {
  const MainNavigation({Key? key}) : super(key: key);

  final List<Widget> _pages = const [
    ModernHomePage(), // We can make this const now
    DiscoverPage(),
    ModernActivitiesPage(),
    ModernChatsPage(),
    ModernProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    // ** 2. PROVIDE THE CUBIT **
    return BlocProvider(
      create: (context) => NavigationCubit(),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, authState) {
          // Your existing logout listener
          if (authState is AuthUnauthenticated) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => const ModernWelcomePage(),
              ),
              (Route<dynamic> route) => false,
            );
          }
        },
        // ** 3. LISTEN TO THE CUBIT FOR NAVIGATION **
        child: BlocBuilder<NavigationCubit, int>(
          builder: (context, currentIndex) {
            return Scaffold(
              // ** 4. USE CUBIT STATE FOR BODY **
              body: IndexedStack(index: currentIndex, children: _pages),
              bottomNavigationBar: Container(
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Color(0xFF2D2D2D), width: 1),
                  ),
                ),
                child: BottomNavigationBar(
                  // ** 5. USE CUBIT STATE AND CUBIT METHOD **
                  currentIndex: currentIndex,
                  onTap: (index) {
                    // Call the cubit to change the page
                    context.read<NavigationCubit>().navigateTo(index);
                  },
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: Colors.black,
                  // ... rest of your BottomNavigationBar ...
                  selectedItemColor: const Color(0xFF6C5CE7),
                  unselectedItemColor: const Color(0xFF9E9E9E),
                  showSelectedLabels: true,
                  showUnselectedLabels: true,
                  selectedFontSize: 12,
                  unselectedFontSize: 12,
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home_outlined),
                      activeIcon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.search),
                      activeIcon: Icon(Icons.search),
                      label: 'Discover',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.calendar_today_outlined),
                      activeIcon: Icon(Icons.calendar_today),
                      label: 'Activities',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.chat_bubble_outline),
                      activeIcon: Icon(Icons.chat_bubble),
                      label: 'Chats',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.person_outline),
                      activeIcon: Icon(Icons.person),
                      label: 'Profile',
                    ),
                  ],
                ),
              ),
              // ** 6. UPDATE FAB VISIBILITY **
              floatingActionButton:
                  currentIndex ==
                      0 // Use cubit state
                  ? FloatingActionButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ModernCreatePostPage(),
                          ),
                        );
                      },
                      backgroundColor: const Color(0xFF6C5CE7),
                      child: const Icon(Icons.add, size: 32),
                    )
                  : null,
            );
          },
        ),
      ),
    );
  }
}
