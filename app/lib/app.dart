import 'package:copycast_app/api/daemon_address.dart';
import 'package:copycast_app/api/daemon_client.dart';
import 'package:copycast_app/daemon_scope.dart';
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
///
/// [client] is for tests. When it is null, the app talks to the daemon at
/// its default address, and closes the client when it stops.
class CopyCastApp extends StatefulWidget {
  const CopyCastApp({super.key, this.locale, this.client});

  final Locale? locale;
  final DaemonClient? client;

  @override
  State<CopyCastApp> createState() => _CopyCastAppState();
}

class _CopyCastAppState extends State<CopyCastApp> {
  late final DaemonClient _client;
  late final bool _ownsClient;

  @override
  void initState() {
    super.initState();
    _ownsClient = widget.client == null;
    _client = widget.client ?? DaemonClient(baseUrl: const DaemonAddress().apiUri);
  }

  @override
  void dispose() {
    if (_ownsClient) _client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DaemonScope(
      client: _client,
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
        theme: buildTvTheme(),
        shortcuts: {...WidgetsApp.defaultShortcuts, ...tvShortcuts},
        actions: {...WidgetsApp.defaultActions, ...tvActions()},
        locale: widget.locale,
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
      ),
    );
  }
}
