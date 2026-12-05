import 'package:flutter/material.dart';

/// Tema de la marca DealHunter: negro verdoso, lima y crema.
class AppTheme {
  static const Color lime = Color(0xFFD5FF3B);
  static const Color ink = Color(0xFF0A0F0B);
  static const Color cream = Color(0xFFF4F1EA);

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: lime,
    onPrimary: ink,
    secondary: lime,
    onSecondary: ink,
    secondaryContainer: lime,
    onSecondaryContainer: ink,
    error: Color(0xFFF28B82),
    onError: ink,
    surface: ink,
    onSurface: cream,
    onSurfaceVariant: Color(0xFFA3AAA5),
    surfaceContainer: Color(0xFF161C18),
    surfaceContainerHighest: Color(0xFF222A25),
    outline: Color(0xFF4A524D),
    outlineVariant: Color(0xFF2A322D),
  );

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: ink,
    onPrimary: cream,
    secondary: ink,
    onSecondary: cream,
    secondaryContainer: lime,
    onSecondaryContainer: ink,
    error: Color(0xFFB3261E),
    onError: Colors.white,
    surface: cream,
    onSurface: ink,
    onSurfaceVariant: Color(0xFF5F6661),
    surfaceContainer: Colors.white,
    surfaceContainerHighest: Color(0xFFE8E4D9),
    outline: Color(0xFF8A908C),
    outlineVariant: Color(0xFFDAD6CB),
  );

  static ThemeData get light => _build(_lightScheme);

  static ThemeData get dark => _build(_darkScheme);

  static ThemeData _build(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    final focusColor = isDark ? lime : ink;
    const radius = BorderRadius.all(Radius.circular(16));

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        border: border(scheme.outlineVariant),
        enabledBorder: border(scheme.outlineVariant),
        focusedBorder: border(focusColor, 2),
        errorBorder: border(scheme.error),
        focusedErrorBorder: border(scheme.error, 2),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? lime : ink,
          foregroundColor: isDark ? ink : cream,
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
          shape: const RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? lime : ink,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: lime,
        foregroundColor: ink,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: lime,
        labelStyle: TextStyle(color: ink, fontWeight: FontWeight.w700),
        side: BorderSide.none,
        shape: StadiumBorder(),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: lime,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? ink
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: scheme.surfaceContainerHighest,
          selectedForegroundColor: scheme.onSurface,
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
