import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/daemon_scope.dart';
import 'package:copycast_app/features/home/home_section.dart';
import 'package:copycast_app/features/home/section_tile.dart';
import 'package:copycast_app/features/library/media_card.dart';
import 'package:copycast_app/features/library/media_detail_page.dart';
import 'package:copycast_app/features/library/media_grid_page.dart';
import 'package:copycast_app/features/section/section_page.dart';
import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:copycast_app/widgets/load_view.dart';
import 'package:material_ui/material_ui.dart';

/// How many items the home row shows.
const homeRowLength = 12;

/// First screen: one tile per section, then a row of items of the library.
/// The first tile has the focus.
///
/// The row will show the media to resume (#36) and the recent ones once the
/// daemon gives them; until then it shows the first items of the library.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.homeTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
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
            const SizedBox(height: 48),
            Semantics(header: true, child: Text(strings.inYourLibrary, style: theme.textTheme.titleLarge)),
            const SizedBox(height: 16),
            LoadView<List<MediaItem>>(
              compact: true,
              load: () => DaemonScope.of(context).listLibraryItems(),
              isEmpty: (items) => items.isEmpty,
              emptyMessage: strings.emptyLibrary,
              builder: (context, items) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  children: [
                    for (final item in items.take(homeRowLength))
                      Padding(
                        padding: const EdgeInsets.only(right: 24),
                        child: MediaCard(item: item, onActivate: () => openMediaDetail(context, item)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, HomeSection section) {
    final kind = section.kind;
    final label = section.label(AppLocalizations.of(context)!);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => kind == null ? SectionPage(section: section) : MediaGridPage(kind: kind, title: label),
      ),
    );
  }
}
