import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:dealhunter/core/theme/theme_view_model.dart';

void main() {
  setUp(() {
    // Almacenamiento en memoria: cada prueba empieza vacia.
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('sin nada guardado usa el tema del sistema', () async {
    final viewModel = ThemeViewModel();
    await viewModel.load();
    expect(viewModel.themeMode, ThemeMode.system);
  });

  test('el tema elegido se mantiene al "reabrir la app"', () async {
    final first = ThemeViewModel();
    await first.setThemeMode(ThemeMode.dark);
    expect(first.themeMode, ThemeMode.dark);

    // Un ViewModel nuevo simula cerrar y abrir la app.
    final second = ThemeViewModel();
    await second.load();
    expect(second.themeMode, ThemeMode.dark);
  });

  test('un valor guardado desconocido vuelve al tema del sistema', () async {
    await SharedPreferencesAsync().setString('theme_mode', 'rosa');
    final viewModel = ThemeViewModel();
    await viewModel.load();
    expect(viewModel.themeMode, ThemeMode.system);
  });

  test('setThemeMode avisa a la vista solo si el tema cambia', () async {
    final viewModel = ThemeViewModel();
    var notified = 0;
    viewModel.addListener(() => notified++);

    await viewModel.setThemeMode(ThemeMode.light);
    await viewModel.setThemeMode(ThemeMode.light);

    expect(notified, 1);
  });
}
