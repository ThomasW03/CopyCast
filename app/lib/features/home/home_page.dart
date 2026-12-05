import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// First screen of the app. It will become the home of the library (#34).
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(strings.homeTitle)),
      body: Center(
        child: Text(strings.homeEmpty, style: Theme.of(context).textTheme.bodyLarge),
      ),
    );
  }
}
