import 'package:flutter/material.dart';

/// Todo(Mich): interruptor de tema claro/oscuro (PR 2). Jandry lo usa en el
/// perfil.
class ThemeToggleTile extends StatelessWidget {
  const ThemeToggleTile({super.key});

  @override
  Widget build(BuildContext context) {
    return const ListTile(title: Text('Tema (pendiente)'));
  }
}
