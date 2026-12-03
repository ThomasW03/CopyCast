import 'package:copycast_app/features/home/home_page.dart';
import 'package:copycast_app/focus/tv_shortcuts.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:copycast_app/theme/tv_theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

/// Root of the living-room app.
///
/// [locale] is for tests and the settings screen. When it is null, the
/// system language is used, and French or English is chosen from it.
class CopyCastApp extends StatelessWidget {
  const CopyCastApp({super.key, this.locale});

  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      theme: buildTvTheme(),
      shortcuts: {...WidgetsApp.defaultShortcuts, ...tvShortcuts},
      actions: {...WidgetsApp.defaultActions, ...tvActions()},
      locale: locale,
      // Material and Cupertino come from material_ui and cupertino_ui, the
      // packages MaterialApp uses. The generated list points to the older
      // Flutter ones, so it is not used here.
      localizationsDelegates: const [
        GlobalWidgetsLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        AppLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomePage(),
    );
  }
}
