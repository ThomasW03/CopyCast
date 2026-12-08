import 'package:copycast_app/api/errors.dart';
import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/daemon_scope.dart';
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

/// First screen: the name of the video club, one label per section, then the
/// shelves. The first label has the focus.
///
/// The shelves of the media to resume (#36) and of the recent ones stay empty
/// until the daemon gives them. Then the library has one shelf per kind of
/// media it holds, with the first items of that kind. An empty or unreachable
/// library replaces them all with a message.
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
            LoadView<List<MediaItem>>(
              compact: true,
              load: () => DaemonScope.of(context).listLibraryItems(),
              isEmpty: (items) => items.isEmpty,
              emptyBuilder: (context) => HomeShelfMessage(title: strings.emptyLibrary, leaningTape: strings.emptyTape),
              errorBuilder: (context, error, retry) {
                final unreachable = error is ConnectionException;
                return HomeShelfMessage(
                  title: unreachable ? strings.errorUnreachableTitle : describeLoadError(error, strings),
                  hint: unreachable ? strings.errorUnreachableHint : null,
                  action: TvButton(label: strings.retry, onActivate: retry),
                );
              },
              builder: (context, items) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _heading(context, strings.resumeShelf),
                  EmptyShelf(message: strings.resumeShelfEmpty),
                  const SizedBox(height: 40),
                  _heading(context, strings.recentShelf),
                  EmptyShelf(message: strings.recentShelfEmpty),
                  const SizedBox(height: 40),
                  _heading(context, strings.inYourLibrary),
                  ..._libraryShelves(context, strings, items),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
    final kind = section.kind;
    final label = section.label(AppLocalizations.of(context)!);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => kind == null ? SectionPage(section: section) : MediaGridPage(kind: kind, title: label),
      ),
    );
  }
}
