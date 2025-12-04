import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:post_list/core/theme/app_theme.dart';
import 'package:post_list/data/repositories/posts_repository.dart';
import 'package:post_list/logic/bloc/post_bloc.dart';
import 'package:post_list/presentation/screens/post_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Initialize the Bloc and inject the Repository dependency.
      // Cascade operator (..) is used to trigger the initial data fetch immediately.
      create: (context) => PostBloc(PostsRepository())..add(LoadInitialPost()),
      child: MaterialApp(theme: AppTheme.lightTheme, home: PostScreen()),
    );
  }
}
