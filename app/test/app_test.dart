import 'package:copycast_app/app.dart';
import 'package:copycast_app/features/home/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the home screen is shown in English', (tester) async {
    await tester.pumpWidget(const CopyCastApp(locale: Locale('en')));

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('No media yet.'), findsOneWidget);
  });

  testWidgets('the home screen is shown in French', (tester) async {
    await tester.pumpWidget(const CopyCastApp(locale: Locale('fr')));

    expect(find.text('Bibliothèque'), findsOneWidget);
    expect(find.text("Aucun média pour l'instant."), findsOneWidget);
  });

  testWidgets('the text is large enough to read from the sofa', (tester) async {
    await tester.pumpWidget(const CopyCastApp(locale: Locale('en')));

    final text = tester.widget<Text>(find.text('No media yet.'));
    expect(text.style?.fontSize, greaterThanOrEqualTo(24));
  });
}
