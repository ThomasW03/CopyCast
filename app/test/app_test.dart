import 'package:copycast_app/app.dart';
import 'package:copycast_app/features/home/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_daemon.dart';

void main() {
  testWidgets('the home screen is shown in English', (tester) async {
    await tester.pumpWidget(CopyCastApp(locale: const Locale('en'), client: FakeDaemon().client));

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('CopyCast Video Club'), findsOneWidget);
    expect(find.text('Movies'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('the home screen is shown in French', (tester) async {
    await tester.pumpWidget(CopyCastApp(locale: const Locale('fr'), client: FakeDaemon().client));

    expect(find.text('CopyCast Vidéo Club'), findsOneWidget);
    expect(find.text('Films'), findsOneWidget);
    expect(find.text('Réglages'), findsOneWidget);
  });

  testWidgets('the text is large enough to read from the sofa', (tester) async {
    await tester.pumpWidget(CopyCastApp(locale: const Locale('en'), client: FakeDaemon().client));

    final text = tester.widget<Text>(find.text('Movies'));
    final style = DefaultTextStyle.of(tester.element(find.text('Movies'))).style.merge(text.style);
    expect(style.fontSize, greaterThanOrEqualTo(24));
  });
}
