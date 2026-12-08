import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/api/models/media_kind.dart';
import 'package:copycast_app/daemon_scope.dart';
import 'package:copycast_app/features/library/media_card.dart';
import 'package:copycast_app/features/library/media_detail_page.dart';
import 'package:copycast_app/features/library/media_search.dart';
import 'package:copycast_app/features/library/search_field.dart';
import 'package:copycast_app/features/section/empty_section.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:copycast_app/widgets/load_view.dart';
import 'package:copycast_app/widgets/navigation_buttons.dart';
import 'package:copycast_app/widgets/screen_header.dart';
import 'package:material_ui/material_ui.dart';

/// Every item of one kind, as a grid of cards, with a search box above.
/// The first card has the focus; the up arrow reaches the search box.
class MediaGridPage extends StatefulWidget {
  const MediaGridPage({super.key, required this.kind, required this.title});

  final MediaKind kind;
  final String title;

  @override
  State<MediaGridPage> createState() => _MediaGridPageState();
}

class _MediaGridPageState extends State<MediaGridPage> {
  final _search = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      body: LoadView<List<MediaItem>>(
        load: () => DaemonScope.of(context).listLibraryItems(kind: widget.kind),
        isEmpty: (items) => items.isEmpty,
        emptyBuilder: (context) => EmptySection(title: widget.title),
        builder: (context, items) => _content(context, strings, items),
      ),
    );
  }

  Widget _content(BuildContext context, AppLocalizations strings, List<MediaItem> items) {
    final found = searchMedia(items, _query);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(
          title: widget.title,
          leading: const HomeTvButton(),
          count: found.isEmpty ? null : _count(strings, found.length),
          trailing: SearchField(
            controller: _search,
            label: strings.search,
            onChanged: (query) => setState(() => _query = query),
          ),
        ),
        Expanded(
          child: found.isEmpty
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(96, 48, 96, 48),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(strings.noResults(_query.trim()), style: Theme.of(context).textTheme.bodyLarge),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(90, 32, 90, 48),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 24,
                    children: [
                      for (final (index, item) in found.indexed)
                        MediaCard(
                          item: item,
                          autofocus: index == 0,
                          onActivate: () => openMediaDetail(context, item),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  String _count(AppLocalizations strings, int count) {
    return switch (widget.kind) {
      MediaKind.movie => strings.movieCount(count),
      MediaKind.episode || MediaKind.podcastEpisode => strings.episodeCount(count),
      MediaKind.track => strings.trackCount(count),
    };
  }
}
