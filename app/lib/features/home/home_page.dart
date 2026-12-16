import 'package:copycast_app/api/daemon_client.dart';
import 'package:copycast_app/api/errors.dart';
import 'package:copycast_app/api/models/library_sort.dart';
import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/daemon_scope.dart';
import 'package:copycast_app/features/collection/collection_grid_page.dart';
import 'package:copycast_app/features/home/home_section.dart';
import 'package:copycast_app/features/home/home_shelf_message.dart';
import 'package:copycast_app/features/home/media_shelf.dart';
import 'package:copycast_app/features/home/section_tab.dart';
import 'package:copycast_app/features/library/media_detail_page.dart';
import 'package:copycast_app/features/library/media_grid_page.dart';
import 'package:copycast_app/features/section/section_page.dart';
import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:copycast_app/widgets/load_view.dart';
import 'package:copycast_app/widgets/tv_button.dart';
import 'package:material_ui/material_ui.dart';

/// How many items each home row shows.
const homeRowLength = 12;

/// What the home screen shows, read from the daemon in one go.
class _HomeData {
  const _HomeData({required this.library, required this.resume, required this.recent});

  /// Every item, for the shelves of each kind.
  final List<MediaItem> library;

  /// Items with a saved position, to resume.
  final List<MediaItem> resume;

  /// The newest items first.
  final List<MediaItem> recent;
}

/// First screen: the name of the video club, one label per section, then the
/// shelves. The first label has the focus.
///
/// The shelves "Continue watching" and "New arrivals" come from the daemon and
/// say so when they are empty. Then the library has one shelf per kind of
/// media it holds. An empty or unreachable library replaces them all with a
/// message.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// The last section that had the focus. Its label stays red while the focus
  /// is on the shelf.
  var _current = HomeSection.values.first;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(48, 24, 48, 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: Text(strings.homeTitle, style: theme.textTheme.headlineMedium)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 20,
              runSpacing: 20,
              children: [
                for (final section in HomeSection.values)
                  Focus(
                    canRequestFocus: false,
                    skipTraversal: true,
                    onFocusChange: (focused) {
                      if (focused) setState(() => _current = section);
                    },
                    child: TvFocusable(
                      label: section.label(strings),
                      autofocus: section == HomeSection.values.first,
                      onActivate: () => _open(context, section),
                      child: SectionTab(label: section.label(strings), current: section == _current),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            LoadView<_HomeData>(
              compact: true,
              load: () => _load(DaemonScope.of(context)),
              isEmpty: (data) => data.library.isEmpty,
              emptyBuilder: (context) => HomeShelfMessage(title: strings.emptyLibrary, leaningTape: strings.emptyTape),
              errorBuilder: (context, error, retry) {
                final unreachable = error is ConnectionException;
                return HomeShelfMessage(
                  title: unreachable ? strings.errorUnreachableTitle : describeLoadError(error, strings),
                  hint: unreachable ? strings.errorUnreachableHint : null,
                  action: TvButton(label: strings.retry, onActivate: retry),
                );
              },
              builder: (context, data) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _heading(context, strings.resumeShelf),
                  _shelf(context, data.resume, strings.resumeShelfEmpty),
                  const SizedBox(height: 40),
                  _heading(context, strings.recentShelf),
                  _shelf(context, data.recent, strings.recentShelfEmpty),
                  const SizedBox(height: 40),
                  _heading(context, strings.inYourLibrary),
                  ..._libraryShelves(context, strings, data.library),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The three lists the screen needs, asked at the same time.
  static Future<_HomeData> _load(DaemonClient client) async {
    final lists = await Future.wait<List<MediaItem>>([
      client.listLibraryItems(),
      client.listLibraryItems(resume: true, limit: homeRowLength),
      client.listLibraryItems(sort: LibrarySort.added, limit: homeRowLength),
    ]);
    return _HomeData(library: lists[0], resume: lists[1], recent: lists[2]);
  }

  /// A shelf of [items], or its explanation when there is none.
  Widget _shelf(BuildContext context, List<MediaItem> items, String emptyMessage) {
    if (items.isEmpty) return EmptyShelf(message: emptyMessage);
    return MediaShelf(items: items, onActivate: (item) => openMediaDetail(context, item));
  }

  /// One shelf per kind, in the order of the sections.
  List<Widget> _libraryShelves(BuildContext context, AppLocalizations strings, List<MediaItem> items) {
    final widgets = <Widget>[];
    for (final section in HomeSection.values) {
      final found = items.where((item) => item.kind == section.kind).take(homeRowLength).toList();
      if (found.isEmpty) continue;
      widgets.addAll([
        const SizedBox(height: 24),
        Semantics(header: true, child: Text(section.label(strings), style: Theme.of(context).textTheme.titleLarge)),
        const SizedBox(height: 16),
        MediaShelf(items: found, onActivate: (item) => openMediaDetail(context, item)),
      ]);
    }
    return widgets;
  }

  Widget _heading(BuildContext context, String text) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Text(text, style: theme.textTheme.titleLarge!.copyWith(color: theme.colorScheme.onSurfaceVariant)),
    );
  }

  void _open(BuildContext context, HomeSection section) {
    final label = section.label(AppLocalizations.of(context)!);
    final collectionKind = section.collectionKind;
    final kind = section.kind;
    final Widget page;
    if (collectionKind != null) {
      page = CollectionGridPage(kind: collectionKind, title: label);
    } else if (kind != null) {
      page = MediaGridPage(kind: kind, title: label);
    } else {
      page = SectionPage(section: section);
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}
