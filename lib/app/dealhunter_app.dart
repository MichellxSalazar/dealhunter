import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:dealhunter/core/router/app_router.dart';
import 'package:dealhunter/core/theme/app_theme.dart';
import 'package:dealhunter/core/theme/theme_view_model.dart';
import 'package:dealhunter/features/auth/presentation/auth_view_model.dart';

class DealHunterApp extends StatefulWidget {
  const DealHunterApp({super.key});

  @override
  State<DealHunterApp> createState() => _DealHunterAppState();
}

class _DealHunterAppState extends State<DealHunterApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = buildRouter(context.read<AuthViewModel>());
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'DealHunter',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: context.watch<ThemeViewModel>().themeMode,
      routerConfig: _router,
    );
  }
}
