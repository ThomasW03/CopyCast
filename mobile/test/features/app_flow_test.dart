import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/app.dart';
import 'package:copycast_remote/discovery/daemon_discovery.dart';
import 'package:copycast_remote/pairing/saved_pairing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_daemon.dart';
import '../support/fakes.dart';

const _address = DaemonAddress(host: '192.168.1.20');
const _paired = SavedPairing(address: _address, token: 'demo-token-not-a-secret');

void main() {
  late FakeDaemon daemon;
  late MemoryPairingStore store;
  late FakeDiscovery discovery;

  setUp(() {
    daemon = FakeDaemon();
    store = MemoryPairingStore();
    discovery = FakeDiscovery([const DiscoveredDaemon(name: 'CopyCast', address: _address, version: '0.1.0')]);
  });

  Future<void> launch(WidgetTester tester, {Locale locale = const Locale('en')}) async {
    // A phone screen of 360 x 800.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      CopyCastRemoteApp(
        store: store,
        discovery: discovery,
        clientFactory: daemon.client,
        eventStreamFactory: daemon.events,
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
  }

  group('pairing', () {
    testWidgets('an unpaired phone lists the media centers found', (tester) async {
      await launch(tester);

      expect(find.text('Find your media center'), findsOneWidget);
      expect(find.text('CopyCast'), findsOneWidget);
      expect(find.text('192.168.1.20:7878'), findsOneWidget);
    });

    testWidgets('a daemon found is paired with the code and the remote opens', (tester) async {
      await launch(tester);

      await tester.tap(find.text('CopyCast'));
      await tester.pumpAndSettle();
      expect(find.text('Pair this phone'), findsOneWidget);

      await tester.tap(find.text('Show the code on the TV'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '000000');
      await tester.tap(find.text('Pair'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Wrong or expired code'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '482913');
      await tester.tap(find.text('Pair'));
      await tester.pumpAndSettle();

      expect(find.text('Big Buck Bunny'), findsOneWidget);
      expect(store.saved?.address, _address);
      expect(store.saved?.token, 'demo-token-not-a-secret');
    });

    testWidgets('the device name typed is sent to the daemon', (tester) async {
      await launch(tester);
      await tester.tap(find.text('CopyCast'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Pixel 8');
      await tester.tap(find.text('Show the code on the TV'));
      await tester.pumpAndSettle();

      final request = daemon.requests.lastWhere((r) => r.url.path.endsWith('/pairing/requests'));
      expect(request.body, '{"device_name":"Pixel 8"}');
    });

    testWidgets('a typed address is checked before pairing', (tester) async {
      discovery.daemons = [];
      await launch(tester);
      expect(find.text('No media center found.'), findsOneWidget);

      await tester.tap(find.text('Connect'));
      await tester.pump();
      expect(find.text('Enter an address such as 192.168.1.20.'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextFormField, 'IP address or name'), '192.168.1.20');
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();

      expect(find.text('Pair this phone'), findsOneWidget);
      expect(daemon.requests.last.url.toString(), 'http://192.168.1.20:7878/api/v1/health');
    });

    testWidgets('an address that does not answer stays on the first screen', (tester) async {
      daemon.failing = true;
      await launch(tester);

      await tester.tap(find.text('CopyCast'));
      await tester.pumpAndSettle();

      expect(find.text('Find your media center'), findsOneWidget);
      expect(find.textContaining('does not answer'), findsOneWidget);
    });
  });

  group('remote', () {
    setUp(() => store.saved = _paired);

    testWidgets('a paired phone opens on the remote with what plays', (tester) async {
      await launch(tester);

      expect(find.text('Big Buck Bunny'), findsOneWidget);
      expect(find.text('Playing · Movie · 2008'), findsOneWidget);
      expect(find.byTooltip('Pause'), findsOneWidget);
    });

    testWidgets('the buttons send the playback commands', (tester) async {
      await launch(tester);

      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Forward 10 seconds'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Volume up'));
      await tester.pumpAndSettle();

      expect(daemon.commands, [
        {'action': 'pause'},
        isA<Map<String, Object?>>().having((c) => c['action'], 'action', 'seek'),
        {'action': 'set_volume', 'level': 65},
      ]);
    });

    testWidgets('a stopped player disables the transport buttons', (tester) async {
      daemon.playback = {'status': 'stopped', 'volume': 60};
      await launch(tester);

      expect(find.text('Nothing is playing'), findsOneWidget);
      final pause = tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.play_arrow));
      expect(pause.onPressed, isNull);
    });

    testWidgets('a media of the library is played and the remote is shown', (tester) async {
      await launch(tester);

      await tester.tap(find.text('Library').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sintel'));
      await tester.pumpAndSettle();

      expect(daemon.commands.single, {'action': 'play', 'item_id': 2});
      expect(find.byTooltip('Pause'), findsOneWidget);
    });

    testWidgets('the library can show one kind only', (tester) async {
      await launch(tester);
      await tester.tap(find.text('Library').last);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Music'));
      await tester.pumpAndSettle();

      expect(find.text('No media here yet.'), findsOneWidget);
    });

    testWidgets('a lost link shows the reconnecting banner', (tester) async {
      await launch(tester);
      expect(find.textContaining('Reconnecting'), findsNothing);

      await daemon.links.last.close();
      // One frame for the stream to see the link close, one for the banner.
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('Reconnecting'), findsOneWidget);

      // The stream tries again after one second, and the banner goes away.
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(daemon.links, hasLength(2));
      expect(find.textContaining('Reconnecting'), findsNothing);
    });

    testWidgets('forgetting the media center goes back to the first screen', (tester) async {
      await launch(tester);

      await tester.tap(find.byTooltip('Forget this media center'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Forget'));
      await tester.pumpAndSettle();

      expect(find.text('Find your media center'), findsOneWidget);
      expect(store.saved, isNull);
    });

    testWidgets('the remote is in French when the phone is', (tester) async {
      await launch(tester, locale: const Locale('fr'));

      expect(find.text('Télécommande'), findsWidgets);
      expect(find.byTooltip('Pause'), findsOneWidget);
      expect(find.byTooltip('Avancer de 10 secondes'), findsOneWidget);
    });
  });
}
