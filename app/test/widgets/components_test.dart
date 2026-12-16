import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/api/models/media_kind.dart';
import 'package:copycast_app/features/collection/collection_page.dart';
import 'package:copycast_app/features/library/media_card.dart';
import 'package:copycast_app/features/library/media_cover.dart';
import 'package:copycast_app/features/settings/theme_card.dart';
import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:copycast_app/theme/tv_theme.dart';
import 'package:copycast_app/widgets/choice_tabs.dart';
import 'package:copycast_app/widgets/list_row.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../focus/focus_helpers.dart';

const _item = MediaItem(id: 1, kind: MediaKind.episode, title: 'Les Guetteurs', durationMs: 60000);

Future<void> _show(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(1920, 1080);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTvTheme(),
      locale: const Locale('fr'),
      localizationsDelegates: const [
        GlobalWidgetsLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        AppLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

Color? _fill(WidgetTester tester, String text) {
  final box = tester.widget<Container>(find.ancestor(of: find.text(text), matching: find.byType(Container)).first);
  return (box.decoration! as BoxDecoration).color;
}

void main() {
  group('ListRow', () {
    testWidgets('is red with the focus, and says its length to a screen reader', (tester) async {
      var played = 0;
      await _show(
        tester,
        Scaffold(
          body: Column(
            children: [
              ListRow(title: '1. Le premier signal', trailing: '46 min', autofocus: true, onActivate: () => played++),
              ListRow(title: '2. La tour nord', trailing: '44 min', onActivate: () {}),
            ],
          ),
        ),
      );

      expect(_fill(tester, '1. Le premier signal'), VideoClubColors.red);
      expect(_fill(tester, '2. La tour nord'), VideoClubColors.surface);
      expect(focusedLabel(), '1. Le premier signal, 46 min');

      await press(tester, LogicalKeyboardKey.enter);
      expect(played, 1);

      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(_fill(tester, '2. La tour nord'), VideoClubColors.red);
    });

    testWidgets('keeps its width when focused', (tester) async {
      await _show(
        tester,
        Scaffold(body: ListRow(title: 'Un', autofocus: true, onActivate: () {})),
      );

      final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
      expect(scale.scale, 1.0);
    });
  });

  group('ChoiceTabs', () {
    testWidgets('the focus does not choose, activating does', (tester) async {
      var chosen = 0;
      await _show(
        tester,
        Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => ChoiceTabs(
              labels: const ['Saison 1', 'Saison 2'],
              selected: chosen,
              onSelect: (index) => setState(() => chosen = index),
            ),
          ),
        ),
      );
      Color? fill(String text) => _fill(tester, text);
      expect(fill('Saison 1'), VideoClubColors.red);

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.tap(find.text('Saison 2'));
      await tester.pumpAndSettle();

      expect(chosen, 1);
      expect(fill('Saison 1'), VideoClubColors.cream);
      expect(fill('Saison 2'), VideoClubColors.red);
    });
  });

  group('CollectionPage', () {
    testWidgets('shows the cover, the title, the tabs and the rows, the first row focused', (tester) async {
      await _show(
        tester,
        CollectionPage(
          cover: MediaCover(item: _item, width: CollectionPage.coverWidth * 0.9),
          title: 'Les Guetteurs',
          meta: '2 saisons  ·  16 épisodes',
          tabs: ChoiceTabs(labels: const ['Saison 1', 'Saison 2'], selected: 0, onSelect: (_) {}),
          rows: [
            for (var i = 1; i <= 12; i++)
              ListRow(title: '$i. Épisode', trailing: '4$i min', autofocus: i == 1, onActivate: () {}),
          ],
        ),
      );

      expect(find.text('Les Guetteurs'), findsOneWidget);
      expect(find.text('2 saisons  ·  16 épisodes'), findsOneWidget);
      expect(find.text('Retour'), findsOneWidget);
      expect(find.text('Accueil'), findsOneWidget);
      expect(focusedLabel(), '1. Épisode, 41 min');
    });

    testWidgets('scrolls to the row that gets the focus', (tester) async {
      await _show(
        tester,
        CollectionPage(
          cover: const SizedBox(),
          title: 'Long',
          meta: '30 épisodes',
          rows: [
            for (var i = 1; i <= 30; i++) ListRow(title: 'Ligne $i', autofocus: i == 1, onActivate: () {}),
          ],
        ),
      );
      expect(find.text('Ligne 30'), findsNothing);

      for (var i = 0; i < 29; i++) {
        await press(tester, LogicalKeyboardKey.arrowDown);
      }

      expect(focusedLabel(), 'Ligne 30');
      expect(find.text('Ligne 30'), findsOneWidget);
    });
  });

  group('MediaCard', () {
    testWidgets('a subtitle takes the place of the year', (tester) async {
      await _show(
        tester,
        Scaffold(
          body: MediaCard(
            item: MediaItem(id: 1, kind: MediaKind.episode, title: 'Les Guetteurs', year: 2024, durationMs: 1),
            subtitle: '2 saisons · 16 épisodes',
            onActivate: () {},
          ),
        ),
      );

      expect(find.text('2 saisons · 16 épisodes'), findsOneWidget);
      expect(find.text('2024'), findsNothing);
    });
  });

  group('ThemeCard', () {
    testWidgets('marks the chosen theme', (tester) async {
      await _show(
        tester,
        Scaffold(
          body: Row(
            children: [
              ThemeCard(
                name: 'Vidéoclub',
                colors: const [VideoClubColors.background, VideoClubColors.red, VideoClubColors.cream],
                selected: true,
                onActivate: () {},
              ),
              ThemeCard(
                name: 'Salle obscure',
                colors: const [Color(0xFF0B0B0F), Color(0xFFFFC857), Color(0xFFFFFFFF)],
                selected: false,
                onActivate: () {},
              ),
            ],
          ),
        ),
      );

      expect(find.text('✓ Vidéoclub'), findsOneWidget);
      expect(find.text('Salle obscure'), findsOneWidget);
      final chosen = tester.widget<TvFocusable>(find.byType(TvFocusable).first);
      expect(chosen.selected, isTrue);
    });
  });
}
