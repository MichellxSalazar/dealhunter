import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:dealhunter/features/auth/presentation/auth_view_model.dart';

/// Todo(Madelyn): pantalla real. Aqui se restaura la sesion al abrir la app.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthViewModel>().restoreSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
