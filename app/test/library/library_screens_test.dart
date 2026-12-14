import 'dart:async';

import 'package:copycast_app/app.dart';
import 'package:copycast_app/features/home/home_page.dart';
import 'package:copycast_app/features/home/media_shelf.dart';
import 'package:copycast_app/features/library/covers/podcast_cassette.dart';
import 'package:copycast_app/features/library/covers/series_stack.dart';
import 'package:copycast_app/features/library/covers/vinyl_sleeve.dart';
import 'package:copycast_app/features/library/media_detail_page.dart';
import 'package:copycast_app/features/library/media_grid_page.dart';
import 'package:copycast_app/theme/tv_theme.dart';
import 'package:copycast_app/widgets/cassette_loader.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../api/fixtures.dart';
import '../focus/focus_helpers.dart';
import '../support/fake_daemon.dart';

Future<void> _openApp(WidgetTester tester, FakeDaemon daemon, {bool settle = true}) async {
  tester.view.physicalSize = const Size(1920, 1080);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(CopyCastApp(locale: const Locale('en'), client: daemon.client));
  if (settle) await tester.pumpAndSettle();
}

/// Opens the Movies grid from the home screen.
Future<void> _openMovies(WidgetTester tester, FakeDaemon daemon) async {
  await _openApp(tester, daemon);
  await press(tester, LogicalKeyboardKey.enter);
}

bool _searchHasFocus(WidgetTester tester) {
  final field = tester.widget<EditableText>(find.byType(EditableText));
  return field.focusNode.hasFocus;
}

void main() {
  group('home screen', () {
    testWidgets('shows the items of the library under the sections', (tester) async {
      await _openApp(tester, FakeDaemon());

      expect(find.text('In your library'), findsOneWidget);
      // The new arrivals shelf shows the same movies first.
      expect(find.text('Big Buck Bunny'), findsNWidgets(2));
      expect(find.text('Tears of Steel'), findsNWidgets(2));
      expect(focusedLabel(), 'Movies');
    });

    testWidgets('the resume shelf is empty until an item has a position, new arrivals fill', (tester) async {
      await _openApp(tester, FakeDaemon());

      expect(find.text('Continue watching'), findsOneWidget);
      expect(find.text('Nothing to resume yet.'), findsOneWidget);
      expect(find.text('New arrivals'), findsOneWidget);
      expect(find.text('No new arrivals yet.'), findsNothing);
    });

    testWidgets('an item with a saved position is on the resume shelf', (tester) async {
      final items = readFixture('library-items') as List<Object?>;
      (items.first! as Map<String, Object?>)['resume_position_ms'] = 60000;
      await _openApp(tester, FakeDaemon(items: items));

      expect(find.text('Nothing to resume yet.'), findsNothing);
      expect(find.byType(MediaShelf), findsNWidgets(3));
    });

    testWidgets('the down arrow reaches the items, Enter opens one', (tester) async {
      await _openApp(tester, FakeDaemon());

      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(focusedLabel(), 'Big Buck Bunny, 2008');

      await press(tester, LogicalKeyboardKey.enter);
      expect(find.byType(MediaDetailPage), findsOneWidget);
    });

    testWidgets('an unreachable daemon shows an error and keeps the focus on the sections', (tester) async {
      await _openApp(tester, FakeDaemon()..failing = true);

      expect(find.textContaining('does not answer'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(focusedLabel(), 'Movies');
    });

    testWidgets('only the current section label is red, also from the shelf', (tester) async {
      Color? fill(String label) {
        final box = tester.widget<Container>(
          find.ancestor(of: find.text(label), matching: find.byType(Container)).first,
        );
        return (box.decoration! as BoxDecoration).color;
      }

      await _openApp(tester, FakeDaemon());
      expect(fill('Movies'), VideoClubColors.red);
      expect(fill('Series'), VideoClubColors.cream);

      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(fill('Movies'), VideoClubColors.cream);
      expect(fill('Series'), VideoClubColors.red);

      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(focusedLabel(), isNot('Series'));
      expect(fill('Series'), VideoClubColors.red);
    });

    testWidgets('an empty library says so', (tester) async {
      await _openApp(tester, FakeDaemon(items: []));

      expect(find.text('The library is empty.'), findsOneWidget);
    });
  });

  group('grid', () {
    testWidgets('shows the rewinding cassette while the daemon answers', (tester) async {
      final daemon = FakeDaemon()..answer = Completer<void>();
      await _openApp(tester, daemon, settle: false);
      await tester.pump();

      expect(find.byType(CassetteLoader), findsOneWidget);

      daemon.answer!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(CassetteLoader), findsNothing);
    });

    testWidgets('lists the movies with their year, the first one focused', (tester) async {
      final daemon = FakeDaemon();
      await _openMovies(tester, daemon);

      expect(find.byType(MediaGridPage), findsOneWidget);
      expect(find.text('Sintel'), findsOneWidget);
      expect(find.text('2010'), findsOneWidget);
      expect(find.text('3 movies'), findsOneWidget);
      expect(focusedLabel(), 'Big Buck Bunny, 2008');
      expect(daemon.requests.last, '/api/v1/library/items');
    });

    testWidgets('an error focuses Try again, which loads again', (tester) async {
      final daemon = FakeDaemon();
      await _openApp(tester, daemon);
      daemon.failing = true;
      await press(tester, LogicalKeyboardKey.enter);

      expect(find.textContaining('does not answer'), findsOneWidget);
      expect(find.text('No signal'), findsOneWidget);
      expect(focusedLabel(), 'Try again');

      daemon.failing = false;
      await press(tester, LogicalKeyboardKey.enter);

      expect(find.text('Sintel'), findsOneWidget);
      expect(focusedLabel(), 'Big Buck Bunny, 2008');
    });

    testWidgets('the up arrow reaches Home, then the search box, the down arrow leaves it', (tester) async {
      await _openMovies(tester, FakeDaemon());

      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(focusedLabel(), 'Home');
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(_searchHasFocus(tester), isTrue);

      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(_searchHasFocus(tester), isFalse);
      expect(focusedLabel(), isNotNull);
    });
  });

  group('navigation buttons', () {
    testWidgets('Home on the grid returns to the home screen', (tester) async {
      await _openMovies(tester, FakeDaemon());
      await press(tester, LogicalKeyboardKey.arrowUp);

      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byType(MediaGridPage), findsNothing);
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('the detail has Back to the grid and Home', (tester) async {
      await _openMovies(tester, FakeDaemon());
      await press(tester, LogicalKeyboardKey.enter);

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(MediaGridPage), findsOneWidget);

      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(focusedLabel(), anyOf('Back', 'Home'));

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.byType(MediaGridPage), findsNothing);
      expect(find.byType(MediaDetailPage), findsNothing);
    });
  });

  group('library shelves', () {
    testWidgets('are split by kind, and a kind with nothing has none', (tester) async {
      Map<String, Object?> item(int id, String kind) => {
        'id': id,
        'kind': kind,
        'title': 'Item $id',
        'year': 2024,
        'duration_ms': 60000,
        'poster_url': null,
      };
      await _openApp(tester, FakeDaemon(items: [item(1, 'track'), item(2, 'movie'), item(3, 'track')]));

      // The new arrivals shelf, then one shelf per kind.
      expect(find.byType(MediaShelf), findsNWidgets(3));
      // The section label, then the title of its shelf.
      expect(find.text('Movies'), findsNWidgets(2));
      expect(find.text('Music'), findsNWidgets(2));
      expect(find.text('Series'), findsOneWidget);
      expect(find.text('Podcasts'), findsOneWidget);
    });
  });

  group('covers', () {
    // A series is drawn from its collection, see collections_screens_test.dart.
    for (final (kind, shape) in [('track', VinylSleeve), ('podcast_episode', PodcastCassette)]) {
      testWidgets('a $kind has its own shape, on the shelf and on its detail', (tester) async {
        final item = {'id': 7, 'kind': kind, 'title': 'One', 'year': 2024, 'duration_ms': 60000, 'poster_url': null};
        await _openApp(tester, FakeDaemon(items: [item], collections: []));
        expect(find.byType(shape), findsWidgets);

        await press(tester, LogicalKeyboardKey.arrowDown);
        await press(tester, LogicalKeyboardKey.enter);
        expect(find.byType(MediaDetailPage), findsOneWidget);
        expect(find.byType(shape), findsWidgets);
      });
    }

    testWidgets('a series has its own shape on the shelf', (tester) async {
      final item = {'id': 7, 'kind': 'episode', 'title': 'One', 'year': 2024, 'duration_ms': 60000, 'poster_url': null};
      await _openApp(tester, FakeDaemon(items: [item], collections: []));
      expect(find.byType(SeriesStack), findsWidgets);
    });
  });

  group('button', () {
    testWidgets('is red only while it has the focus', (tester) async {
      Color? fill(String label) {
        final box = tester.widget<Container>(
          find.ancestor(of: find.text(label), matching: find.byType(Container)).first,
        );
        return (box.decoration! as BoxDecoration).color;
      }

      final daemon = FakeDaemon();
      await _openApp(tester, daemon);
      daemon.failing = true;
      await press(tester, LogicalKeyboardKey.enter);

      expect(fill('Try again'), VideoClubColors.red);
      expect(fill('Back'), VideoClubColors.surface);

      await press(tester, LogicalKeyboardKey.arrowRight);

      expect(fill('Try again'), VideoClubColors.surface);
      expect(fill('Back'), VideoClubColors.red);
    });
  });

  group('empty section', () {
    testWidgets('keeps its title and focuses Back', (tester) async {
      await _openMovies(tester, FakeDaemon(items: []));

      expect(find.text('Movies'), findsOneWidget);
      expect(find.text('Nothing on this shelf yet.'), findsOneWidget);
      expect(focusedLabel(), 'Back');
    });
  });

  group('search', () {
    testWidgets('filters as the user types', (tester) async {
      await _openMovies(tester, FakeDaemon());

      await tester.enterText(find.byType(TextField), 'tear');
      await tester.pumpAndSettle();

      expect(find.text('Tears of Steel'), findsOneWidget);
      expect(find.text('Sintel'), findsNothing);
      expect(find.text('Big Buck Bunny'), findsNothing);
    });

    testWidgets('says when nothing matches', (tester) async {
      await _openMovies(tester, FakeDaemon());

      await tester.enterText(find.byType(TextField), 'matrix');
      await tester.pumpAndSettle();

      expect(find.text('No result for “matrix”.'), findsOneWidget);
    });

    testWidgets('Backspace in the box deletes a letter, it does not go back', (tester) async {
      await _openMovies(tester, FakeDaemon());
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await tester.enterText(find.byType(TextField), 'sin');
      await tester.pumpAndSettle();

      await press(tester, LogicalKeyboardKey.backspace);

      expect(find.byType(MediaGridPage), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'si');
    });
  });

  group('detail', () {
    testWidgets('shows the item and focuses Play', (tester) async {
      await _openMovies(tester, FakeDaemon());
      await press(tester, LogicalKeyboardKey.arrowRight);

      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byType(MediaDetailPage), findsOneWidget);
      expect(find.text('Sintel'), findsWidgets);
      expect(find.text('2010  ·  14 min'), findsOneWidget);
      expect(focusedLabel(), 'Play');
    });

    testWidgets('Play says the player is coming', (tester) async {
      await _openMovies(tester, FakeDaemon());
      await press(tester, LogicalKeyboardKey.enter);

      await press(tester, LogicalKeyboardKey.enter);

      expect(find.text('The player is coming soon.'), findsOneWidget);
    });

    testWidgets('Back returns to the grid, on the same card', (tester) async {
      await _openMovies(tester, FakeDaemon());
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.enter);

      await press(tester, LogicalKeyboardKey.escape);

      expect(find.byType(MediaDetailPage), findsNothing);
      expect(focusedLabel(), 'Sintel, 2010');
    });

    testWidgets('an item the daemon does not know shows its error code', (tester) async {
      await _openApp(tester, FakeDaemon());
      final home = tester.element(find.byType(HomePage));
      Navigator.of(home).push(MaterialPageRoute<void>(builder: (_) => const MediaDetailPage(itemId: 999)));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong (not_found).'), findsOneWidget);
      expect(focusedLabel(), 'Try again');
    });
  });
}
