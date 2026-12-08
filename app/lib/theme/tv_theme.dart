import 'package:material_ui/material_ui.dart';

/// Colours of the video club, the look of the living-room app. They match the
/// `vc/` variables of the Figma mockup.
abstract final class VideoClubColors {
  static const background = Color(0xFF2B1B14);
  static const surface = Color(0xFF3D281D);
  static const wood = Color(0xFF7A4B2A);
  static const cream = Color(0xFFF6E7C1);
  static const paper = Color(0xFFFFF8E6);
  static const muted = Color(0xFFCDB894);
  static const red = Color(0xFFE5432F);
  static const yellow = Color(0xFFF2B134);
  static const teal = Color(0xFF2F8F83);
  static const blue = Color(0xFF3D5A99);
  static const plum = Color(0xFF8C3A62);
}

/// Theme for a television seen from the sofa: dark background, high contrast
/// and large text. Sizes are the minimum for reading at 3 metres.
ThemeData buildTvTheme() {
  // Bebas Neue, for titles and buttons, has one weight and only capitals.
  const display = 'Bebas Neue';

  final colorScheme = ColorScheme.fromSeed(
    seedColor: VideoClubColors.red,
    brightness: Brightness.dark,
  ).copyWith(
    primary: VideoClubColors.red,
    onPrimary: VideoClubColors.paper,
    secondary: VideoClubColors.yellow,
    onSecondary: VideoClubColors.background,
    surface: VideoClubColors.surface,
    onSurface: VideoClubColors.cream,
    onSurfaceVariant: VideoClubColors.muted,
    outline: VideoClubColors.wood,
  );

  return ThemeData(
    useMaterial3: true,
    fontFamily: 'DM Sans',
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: VideoClubColors.background,
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontFamily: display, fontSize: 96),
      titleLarge: TextStyle(fontFamily: display, fontSize: 40),
      bodyLarge: TextStyle(fontSize: 28),
      labelLarge: TextStyle(fontFamily: display, fontSize: 40),
    ),
    focusColor: VideoClubColors.paper,
  );
}
