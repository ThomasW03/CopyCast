import 'package:copycast_app/features/home/home_section.dart';
import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder of a section until its screen is built (#34 for the library,
/// #39 for the settings). Its Back button has the focus.
class SectionPage extends StatelessWidget {
  const SectionPage({super.key, required this.section});

  final HomeSection section;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(section.label(strings)),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(strings.comingSoon, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 32),
            TvFocusable(
              label: strings.back,
              autofocus: true,
              onActivate: () => Navigator.of(context).maybePop(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                child: Text(strings.back, style: theme.textTheme.labelLarge),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
