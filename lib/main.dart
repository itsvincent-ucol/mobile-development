import 'package:flutter/material.dart';

import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'viewmodels/app_viewmodel.dart';

void main() {
  runApp(const FixItApp());
}

class FixItApp extends StatefulWidget {
  const FixItApp({super.key});

  @override
  State<FixItApp> createState() => _FixItAppState();
}

class _FixItAppState extends State<FixItApp> {
  final AppViewModel _viewModel = AppViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        return MaterialApp(
          title: 'FixIT Support',
          debugShowCheckedModeBanner: false,
          theme: _viewModel.uiFactory.buildTheme(),
          home: _viewModel.isLoggedIn
              ? HomePage(
                  uiFactory: _viewModel.uiFactory,
                  onToggleTheme: _viewModel.toggleTheme,
                )
              : LoginPage(
                  uiFactory: _viewModel.uiFactory,
                  onToggleTheme: _viewModel.toggleTheme,
                ),
        );
      },
    );
  }
}
