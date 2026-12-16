import 'package:copycast_app/features/home/home_section.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:copycast_app/widgets/screen_header.dart';
import 'package:copycast_app/widgets/tv_button.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder of a section until its screen is built (#39 for the
/// settings). Its Back button has the focus.
class SectionPage extends StatelessWidget {
  const SectionPage({super.key, required this.section});

  final HomeSection section;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(title: section.label(strings)),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(strings.comingSoon, style: theme.textTheme.titleLarge!.copyWith(fontSize: 56)),
                  const SizedBox(height: 32),
                  TvButton(label: strings.back, autofocus: true, onActivate: () => Navigator.of(context).maybePop()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
