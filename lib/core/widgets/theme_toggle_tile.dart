import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:dealhunter/core/theme/theme_view_model.dart';

/// Selector de tema (claro, oscuro o sistema). Jandry lo usa en el perfil.
class ThemeToggleTile extends StatelessWidget {
  const ThemeToggleTile({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeViewModel>().themeMode;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Semantics(
        container: true,
        label: 'Selector de tema',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tema', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode),
                    label: Text('Claro'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode),
                    label: Text('Oscuro'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.settings_suggest),
                    label: Text('Sistema'),
                  ),
                ],
                selected: {mode},
                onSelectionChanged: (selection) {
                  context.read<ThemeViewModel>().setThemeMode(selection.first);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
