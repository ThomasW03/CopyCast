import 'package:copycast_app/app.dart';
import 'package:copycast_app/features/home/home_page.dart';
import 'package:copycast_app/features/library/media_grid_page.dart';
import 'package:copycast_app/features/section/section_page.dart';
import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_daemon.dart';
import 'focus_helpers.dart';

/// The app in English, on a screen as wide as a television, with the
/// example library.
Future<void> _openApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1920, 1080);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(CopyCastApp(locale: const Locale('en'), client: FakeDaemon().client));
  await tester.pumpAndSettle();
}

void main() {
  group('home screen', () {
    testWidgets('the first section has the focus when the app opens', (tester) async {
      await _openApp(tester);

      expect(focusedLabel(), 'Movies');
    });

    testWidgets('the arrows go through the sections in order', (tester) async {
      await _openApp(tester);
      final order = <String?>[focusedLabel()];

      for (var i = 0; i < 4; i++) {
        await press(tester, LogicalKeyboardKey.arrowRight);
        order.add(focusedLabel());
      }

      expect(order, ['Movies', 'Series', 'Music', 'Podcasts', 'Settings']);
    });

    testWidgets('the left arrow comes back', (tester) async {
      await _openApp(tester);

      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.arrowLeft);

      expect(focusedLabel(), 'Movies');
    });

    testWidgets('Back on the home screen leaves it open', (tester) async {
      await _openApp(tester);

      await press(tester, LogicalKeyboardKey.escape);

      expect(find.byType(HomePage), findsOneWidget);
      expect(focusedLabel(), 'Movies');
    });
  });

  group('section screen', () {
    testWidgets('Enter opens the focused section; an empty one focuses Back', (tester) async {
      await _openApp(tester);
      await press(tester, LogicalKeyboardKey.arrowRight);

      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byType(MediaGridPage), findsOneWidget);
      expect(find.text('Series'), findsOneWidget);
      expect(focusedLabel(), 'Back');
    });

    for (final key in [
      LogicalKeyboardKey.escape,
      LogicalKeyboardKey.backspace,
      LogicalKeyboardKey.browserBack,
      LogicalKeyboardKey.gameButtonB,
    ]) {
      testWidgets('${key.debugName} returns home, on the section it came from', (tester) async {
        await _openApp(tester);
        await press(tester, LogicalKeyboardKey.arrowRight);
        await press(tester, LogicalKeyboardKey.arrowRight);
        await press(tester, LogicalKeyboardKey.enter);

        await press(tester, key);

        expect(find.byType(MediaGridPage), findsNothing);
        expect(focusedLabel(), 'Music');
      });
    }

    testWidgets('the Back button returns home too', (tester) async {
      await _openApp(tester);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.enter);

      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byType(MediaGridPage), findsNothing);
      expect(focusedLabel(), 'Series');
    });

    testWidgets('Settings is still a placeholder', (tester) async {
      await _openApp(tester);
      for (var i = 0; i < 4; i++) {
        await press(tester, LogicalKeyboardKey.arrowRight);
      }

      await press(tester, LogicalKeyboardKey.enter);

      expect(find.byType(SectionPage), findsOneWidget);
      expect(focusedLabel(), 'Back');
    });
  });

  group('dialogs', () {
    testWidgets('a dialog closes with Back: no keyboard trap', (tester) async {
      await _openApp(tester);
      showDialog<void>(
        context: tester.element(find.byType(HomePage)),
        builder: (_) => AlertDialog(
          content: TvFocusable(label: 'OK', autofocus: true, onActivate: () {}, child: const Text('OK')),
        ),
      );
      await tester.pumpAndSettle();
      expect(focusedLabel(), 'OK');

      await press(tester, LogicalKeyboardKey.escape);

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(HomePage), findsOneWidget);
      expect(focusedLabel(), 'Movies');
    });
  });
}
