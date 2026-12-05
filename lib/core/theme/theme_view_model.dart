import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Guarda y aplica el tema (claro, oscuro o el del sistema).
/// Es lo unico que va en shared_preferences: nunca tokens ni sesion.
class ThemeViewModel extends ChangeNotifier {
  ThemeViewModel({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'theme_mode';

  final SharedPreferencesAsync _preferences;

  ThemeMode themeMode = ThemeMode.system;

  /// Lee el tema guardado. Si falla o no hay nada, usa el del sistema.
  Future<void> load() async {
    try {
      final saved = await _preferences.getString(_key);
      themeMode = _fromName(saved);
    } catch (error) {
      debugPrint('No se pudo leer el tema: $error');
      themeMode = ThemeMode.system;
    }
    notifyListeners();
  }

  /// Cambia el tema al instante y lo guarda.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == themeMode) return;
    themeMode = mode;
    notifyListeners();
    try {
      await _preferences.setString(_key, mode.name);
    } catch (error) {
      debugPrint('No se pudo guardar el tema: $error');
    }
  }

  static ThemeMode _fromName(String? name) {
    switch (name) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
