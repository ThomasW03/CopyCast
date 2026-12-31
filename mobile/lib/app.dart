import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/discovery/daemon_discovery.dart';
import 'package:copycast_remote/discovery/mdns_discovery.dart';
import 'package:copycast_remote/features/connect/connect_page.dart';
import 'package:copycast_remote/features/home/remote_home.dart';
import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:copycast_remote/pairing/pairing_store.dart';
import 'package:copycast_remote/pairing/saved_pairing.dart';
import 'package:copycast_remote/remote_dependencies.dart';
import 'package:copycast_remote/theme/remote_theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

/// Root of the remote app.
///
/// Every argument is for tests. Left out, the app uses the real network and
/// the secure storage of the phone, and the system language.
class CopyCastRemoteApp extends StatefulWidget {
  const CopyCastRemoteApp({
    super.key,
    this.store,
    this.discovery,
    this.clientFactory,
    this.eventStreamFactory,
    this.locale,
  });

  final PairingStore? store;
  final DaemonDiscovery? discovery;
  final ClientFactory? clientFactory;
  final EventStreamFactory? eventStreamFactory;
  final Locale? locale;

  @override
  State<CopyCastRemoteApp> createState() => _CopyCastRemoteAppState();
}

class _CopyCastRemoteAppState extends State<CopyCastRemoteApp> {
  late final PairingStore _store = widget.store ?? SecurePairingStore();
  late final DaemonDiscovery _discovery = widget.discovery ?? MdnsDiscovery();

  static DaemonClient _client(DaemonAddress address, {String? token}) {
    return DaemonClient(baseUrl: address.apiUri, token: token);
  }

  static EventStream _events(DaemonAddress address) => EventStream(url: address.eventsUri);

  @override
  Widget build(BuildContext context) {
    return RemoteDependencies(
      store: _store,
      discovery: _discovery,
      clientFactory: widget.clientFactory ?? _client,
      eventStreamFactory: widget.eventStreamFactory ?? _events,
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
        theme: buildRemoteTheme(Brightness.light),
        darkTheme: buildRemoteTheme(Brightness.dark),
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
        home: _StartPage(store: _store),
      ),
    );
  }
}

/// Opens the remote when the phone is already paired, pairing otherwise.
class _StartPage extends StatefulWidget {
  const _StartPage({required this.store});

  final PairingStore store;

  @override
  State<_StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<_StartPage> {
  late final Future<SavedPairing?> _pairing = widget.store.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _pairing,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final pairing = snapshot.data;
        return pairing == null ? const ConnectPage() : RemoteHome(pairing: pairing);
      },
    );
  }
}
