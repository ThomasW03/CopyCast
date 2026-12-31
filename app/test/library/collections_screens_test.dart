import 'package:copycast_app/app.dart';
import 'package:copycast_app/features/collection/collection_grid_page.dart';
import 'package:copycast_app/features/collection/collection_screen.dart';
import 'package:copycast_app/features/library/covers/podcast_cassette.dart';
import 'package:copycast_app/features/library/covers/series_stack.dart';
import 'package:copycast_app/features/library/covers/vinyl_sleeve.dart';
import 'package:copycast_app/widgets/choice_tabs.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../focus/focus_helpers.dart';
import '../support/fake_daemon.dart';

Future<void> _openApp(WidgetTester tester, FakeDaemon daemon) async {
  tester.view.physicalSize = const Size(1920, 1080);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(CopyCastApp(locale: const Locale('en'), client: daemon.client));
  await tester.pumpAndSettle();
}

/// Opens a home section: [steps] to the right of Movies, then Enter.
Future<void> _openSection(WidgetTester tester, FakeDaemon daemon, int steps) async {
  await _openApp(tester, daemon);
  for (var i = 0; i < steps; i++) {
    await press(tester, LogicalKeyboardKey.arrowRight);
  }
  await press(tester, LogicalKeyboardKey.enter);
}

Map<String, Object?> _track(int id, String title, int number) => {
  'id': id,
  'kind': 'track',
  'title': title,
  'year': 2023,
  'duration_ms': 215000,
  'poster_url': null,
  'collection_id': 11,
  'number': number,
  'artist': 'Mer Basse',
};

void main() {
  group('series', () {
    testWidgets('the series section lists each series as a stack of cases, with its seasons and episodes', (
      tester,
    ) async {
      await _openSection(tester, FakeDaemon(), 1);

      expect(find.byType(CollectionGridPage), findsOneWidget);
      expect(find.byType(SeriesStack), findsOneWidget);
      expect(find.text('Les Guetteurs'), findsOneWidget);
      expect(find.text('2 seasons  ·  16 episodes'), findsOneWidget);
      expect(focusedLabel(), 'Les Guetteurs, 2024');
    });

    testWidgets('Enter opens the series on its first season, with the first episode focused', (tester) async {
      await _openSection(tester, FakeDaemon(), 1);

      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byType(CollectionScreen), findsOneWidget);
      expect(find.byType(ChoiceTabs), findsOneWidget);
      expect(find.text('Season 1'), findsOneWidget);
      expect(find.text('Season 2'), findsOneWidget);
      expect(find.text('Le premier signal'), findsOneWidget);
      expect(find.text('La tour nord'), findsOneWidget);
      expect(focusedLabel(), 'Le premier signal, 46 min');
    });

    testWidgets('a season tab chooses the season, and a season with no episode says so', (tester) async {
      await _openSection(tester, FakeDaemon(), 1);
      await press(tester, LogicalKeyboardKey.enter);

      await tester.tap(find.text('Season 2'));
      await tester.pumpAndSettle();

      expect(find.text('Le premier signal'), findsNothing);
      expect(find.text('Nothing on this shelf yet.'), findsOneWidget);

      await tester.tap(find.text('Season 1'));
      await tester.pumpAndSettle();

      expect(find.text('Le premier signal'), findsOneWidget);
    });

    testWidgets('Back returns to the series grid, on the same card', (tester) async {
      await _openSection(tester, FakeDaemon(), 1);
      await press(tester, LogicalKeyboardKey.enter);

      await press(tester, LogicalKeyboardKey.escape);

      expect(find.byType(CollectionScreen), findsNothing);
      expect(focusedLabel(), 'Les Guetteurs, 2024');
    });
  });

  group('albums', () {
    testWidgets('the music section lists the albums with their artist and track count', (tester) async {
      await _openSection(tester, FakeDaemon(), 2);

      expect(find.byType(CollectionGridPage), findsOneWidget);
      expect(find.byType(VinylSleeve), findsOneWidget);
      expect(find.text('Lignes de côte'), findsOneWidget);
      expect(find.text('Mer Basse  ·  2 tracks'), findsOneWidget);
    });

    testWidgets('an album lists its tracks in order, with no season tab', (tester) async {
      final daemon = FakeDaemon(collectionItems: [_track(6, 'Marée haute', 1), _track(7, 'Lignes', 2)]);
      await _openSection(tester, daemon, 2);

      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byType(CollectionScreen), findsOneWidget);
      expect(find.byType(ChoiceTabs), findsNothing);
      expect(find.text('Marée haute'), findsOneWidget);
      expect(focusedLabel(), 'Marée haute, 3 min');
    });
  });

  group('podcasts', () {
    testWidgets('the podcasts section lists each podcast as a cassette, with its host and episode count', (
      tester,
    ) async {
      await _openSection(tester, FakeDaemon(), 3);

      expect(find.byType(CollectionGridPage), findsOneWidget);
      expect(find.byType(PodcastCassette), findsOneWidget);
      expect(find.text('Radios de nuit'), findsOneWidget);
      expect(find.text('Émission hebdomadaire  ·  2 episodes'), findsOneWidget);
    });
  });

  group('home shelves', () {
    testWidgets('new arrivals show the newest item first', (tester) async {
      Map<String, Object?> item(int id, String title, String added) => {
        'id': id,
        'kind': 'movie',
        'title': title,
        'year': 2024,
        'duration_ms': 60000,
        'poster_url': null,
        'added_at': added,
      };
      final daemon = FakeDaemon(
        items: [item(1, 'Older', '2026-01-01T10:00:00Z'), item(2, 'Newer', '2026-12-01T10:00:00Z')],
      );
      await _openApp(tester, daemon);

      await press(tester, LogicalKeyboardKey.arrowDown);

      expect(focusedLabel(), 'Newer, 2024');
      expect(daemon.requests, contains('/api/v1/library/items'));
    });
  });
}
