import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:copycast_app/focus/tv_shortcuts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'focus_helpers.dart';

/// Two focusable boxes in an app that has the TV keys.
Widget _twoBoxes({required List<String> activated}) {
  return MaterialApp(
    theme: ThemeData(focusColor: const Color(0xFFFFC857)),
    shortcuts: {...WidgetsApp.defaultShortcuts, ...tvShortcuts},
    actions: {...WidgetsApp.defaultActions, ...tvActions()},
    home: Scaffold(
      body: Column(
        children: [
          for (final name in ['first', 'second'])
            TvFocusable(
              label: name,
              autofocus: name == 'first',
              onActivate: () => activated.add(name),
              child: SizedBox(width: 100, height: 50, child: Text(name)),
            ),
        ],
      ),
    ),
  );
}

Color? _borderColor(WidgetTester tester, String name) {
  final container = tester.widget<AnimatedContainer>(
    find.ancestor(of: find.text(name), matching: find.byType(AnimatedContainer)),
  );
  final decoration = container.decoration! as BoxDecoration;
  return (decoration.border! as Border).top.color;
}

void main() {
  testWidgets('taking the focus before the first layout does not throw', (tester) async {
    // On a real device the autofocus can land between build and layout.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: TvFocusable(label: 'first', autofocus: true, onActivate: () {}, child: const Text('first')),
          ),
        ),
      ),
      phase: EnginePhase.build,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(focusedLabel(), 'first');
  });

  testWidgets('the focused widget has a visible border, the others none', (tester) async {
    await tester.pumpWidget(_twoBoxes(activated: []));
    await tester.pumpAndSettle();

    expect(focusedLabel(), 'first');
    expect(_borderColor(tester, 'first'), const Color(0xFFFFC857));
    expect(_borderColor(tester, 'second'), Colors.transparent);
  });

  testWidgets('the border follows the focus', (tester) async {
    await tester.pumpWidget(_twoBoxes(activated: []));
    await tester.pumpAndSettle();

    await press(tester, LogicalKeyboardKey.arrowDown);

    expect(focusedLabel(), 'second');
    expect(_borderColor(tester, 'first'), Colors.transparent);
    expect(_borderColor(tester, 'second'), const Color(0xFFFFC857));
  });

  for (final key in [
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.gameButtonA,
  ]) {
    testWidgets('${key.keyLabel.isEmpty ? key.debugName : key.keyLabel} activates the focused widget', (tester) async {
      final activated = <String>[];
      await tester.pumpWidget(_twoBoxes(activated: activated));
      await tester.pumpAndSettle();

      await press(tester, key);

      expect(activated, ['first']);
    });
  }

  testWidgets('a click activates too', (tester) async {
    final activated = <String>[];
    await tester.pumpWidget(_twoBoxes(activated: activated));

    await tester.tap(find.text('second'));

    expect(activated, ['second']);
  });

  testWidgets('a screen reader hears a button with the label', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_twoBoxes(activated: []));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.ancestor(of: find.text('first'), matching: find.byType(Semantics)).first),
      matchesSemantics(label: 'first', isButton: true, hasTapAction: true, isFocusable: true, isFocused: true, hasFocusAction: true),
    );
    semantics.dispose();
  });
}
