import 'package:copycast_app/api/models/collection.dart';
import 'package:copycast_app/api/models/collection_kind.dart';
import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/daemon_scope.dart';
import 'package:copycast_app/features/collection/collection_format.dart';
import 'package:copycast_app/features/collection/collection_page.dart';
import 'package:copycast_app/features/library/media_cover.dart';
import 'package:copycast_app/features/library/media_detail_page.dart';
import 'package:copycast_app/features/library/media_format.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:copycast_app/widgets/choice_tabs.dart';
import 'package:copycast_app/widgets/list_row.dart';
import 'package:copycast_app/widgets/load_view.dart';
import 'package:material_ui/material_ui.dart';

/// One series, album or podcast: its cover, what it holds, and its items. A
/// series has a tab per season, and its items are those of the season chosen.
/// The first item has the focus.
class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key, required this.collection});

  final Collection collection;

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  /// Index of the chosen season, from 0. Used by series only.
  var _season = 0;

  bool get _isSeries => widget.collection.kind == CollectionKind.series;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final collection = widget.collection;
    final cover = coverOf(collection);
    final seasons = collection.seasonCount ?? 0;
    return CollectionPage(
      cover: MediaCover(item: cover, width: MediaCover.widthFor(cover.kind, 290)),
      title: collection.title,
      meta: collectionDetail(strings, collection),
      tabs: _isSeries && seasons > 0
          ? ChoiceTabs(
              labels: [for (var season = 1; season <= seasons; season++) strings.seasonTab(season)],
              selected: _season,
              onSelect: (index) => setState(() => _season = index),
            )
          : null,
      rows: [
        // Keyed by season, so that a new season loads its own items.
        LoadView<List<MediaItem>>(
          key: ValueKey(_season),
          compact: true,
          load: () =>
              DaemonScope.of(context).listCollectionItems(collection.id, season: _isSeries ? _season + 1 : null),
          isEmpty: (items) => items.isEmpty,
          emptyBuilder: (context) => _Empty(text: strings.emptySection),
          builder: (context, items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, item) in items.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ListRow(
                    title: item.title,
                    trailing: formatDuration(item.duration),
                    autofocus: index == 0,
                    onActivate: () => openMediaDetail(context, item),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// What a season or a list says when it has no item.
class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Semantics(
        liveRegion: true,
        child: Text(text, style: theme.textTheme.bodyLarge!.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ),
    );
  }
}
