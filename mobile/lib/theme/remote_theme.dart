import 'package:material_ui/material_ui.dart';

/// Theme of the remote app. It follows the light or dark mode of the phone.
ThemeData buildRemoteTheme(Brightness brightness) {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB3261E), brightness: brightness),
    visualDensity: VisualDensity.standard,
  );
}
