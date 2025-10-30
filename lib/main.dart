import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/chat/chat_bloc.dart';
import 'presentation/bloc/event/event_bloc.dart';
import 'presentation/bloc/post/post_bloc.dart';
import 'presentation/bloc/profile/profile_bloc.dart';
import 'presentation/pages/auth/welcome_page.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthBloc()),
        BlocProvider(create: (context) => ProfileBloc()),
        BlocProvider(create: (context) => PostBloc()),
        BlocProvider(create: (context) => ChatBloc()),
        BlocProvider(create: (context) => EventBloc()),
      ],
      child: MaterialApp(
        title: 'Koodal',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const ModernWelcomePage(),
      ),
    );
  }
}
