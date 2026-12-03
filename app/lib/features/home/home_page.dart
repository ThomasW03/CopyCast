import 'package:copycast_app/features/home/home_section.dart';
import 'package:copycast_app/features/home/section_tile.dart';
import 'package:copycast_app/features/section/section_page.dart';
import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// First screen: one tile per section. The first tile has the focus.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(strings.homeTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(48),
        child: Wrap(
          spacing: 32,
          runSpacing: 32,
          children: [
            for (final section in HomeSection.values)
              TvFocusable(
                label: section.label(strings),
                autofocus: section == HomeSection.values.first,
                onActivate: () => _open(context, section),
                child: SectionTile(icon: section.icon, label: section.label(strings)),
              ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, HomeSection section) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => SectionPage(section: section)),
    );
  }
}
