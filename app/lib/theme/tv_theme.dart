import 'package:material_ui/material_ui.dart';

/// Theme for a television seen from the sofa: dark background, high contrast
/// and large text. Sizes are the minimum for reading at 3 metres.
ThemeData buildTvTheme() {
  const background = Color(0xFF0B0B0F);
  const surface = Color(0xFF1B1B22);
  const accent = Color(0xFFFFC857);

  final colorScheme = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: Brightness.dark,
    surface: surface,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: background,
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontSize: 40, fontWeight: FontWeight.w700),
      titleLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(fontSize: 28),
      labelLarge: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
    ),
    focusColor: accent,
    appBarTheme: const AppBarTheme(
      backgroundColor: surface,
      foregroundColor: Colors.white,
      toolbarHeight: 96,
    ),
  );
}
