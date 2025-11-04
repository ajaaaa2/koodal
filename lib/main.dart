// lib/main.dart
import 'dart:io'; // <-- ADD THIS IMPORT
import 'package:flutter/material.dart';
import 'package:flutter_application_1/presentation/bloc/auth/auth_event.dart';
import 'package:flutter_application_1/presentation/bloc/auth/auth_state.dart';
import 'package:flutter_application_1/presentation/bloc/discover/discover_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/navigation/navigation_cubit.dart';
import 'package:flutter_application_1/presentation/bloc/story/story_bloc.dart';
import 'package:flutter_application_1/presentation/pages/home/main_navigation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/chat/chat_bloc.dart';
import 'presentation/bloc/event/event_bloc.dart';
import 'presentation/bloc/post/post_bloc.dart';
import 'presentation/bloc/profile/profile_bloc.dart';
import 'presentation/pages/auth/welcome_page.dart';
import 'core/theme/app_theme.dart';
import 'presentation/bloc/notification/notification_bloc.dart';
// import 'presentation:bloc/story/story_bloc.dart';
import 'http_overrides.dart'; // <-- ADD THIS IMPORT (FIXES THE ERROR)

void main() {
  // --- ADD THIS LINE ---
  HttpOverrides.global = MyHttpOverrides();
  // --------------------
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      
      providers: [
        BlocProvider(
          create: (context) => AuthBloc()..add(CheckAuthStatus())),
        
        // <-- REMOVED DUPLICATE
        BlocProvider(create: (context) => ProfileBloc()),
        BlocProvider(create: (context) => PostBloc()),
        BlocProvider(create: (context) => ChatBloc()),
        BlocProvider(create: (context) => EventBloc()),
        BlocProvider(create: (context) => NotificationBloc()),
        BlocProvider(create: (context) => StoryBloc()),
        BlocProvider(create: (context) => NavigationCubit()),
        BlocProvider(create: (context) => DiscoverBloc()),
      ],
      child: MaterialApp(
        title: 'Koodal',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              // User is logged in, show the main app
              return const MainNavigation();
            }
            // User is not logged in, show the welcome page
            return const ModernWelcomePage();
          },
        ),
      ),
    );
  }
}