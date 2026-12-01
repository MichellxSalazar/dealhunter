import 'package:flutter/material.dart';

/// Pantalla temporal. Se borra cuando todas las pantallas esten hechas.
class StubPage extends StatelessWidget {
  const StubPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('$title (pendiente)')),
    );
  }
}
