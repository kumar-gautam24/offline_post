// lib/app/app.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_theme.dart';
import '../presentation/features/posts/bloc/post_bloc.dart';
import '../presentation/features/posts/screens/post_list_screen.dart';
import 'di/injection_container.dart';

/// Root application widget.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline Posts',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: BlocProvider(
        create: (_) => sl<PostBloc>(),
        child: const PostListScreen(),
      ),
    );
  }
}
