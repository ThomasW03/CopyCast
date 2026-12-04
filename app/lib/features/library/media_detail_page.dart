import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/daemon_scope.dart';
import 'package:copycast_app/features/library/media_format.dart';
import 'package:copycast_app/features/library/media_poster.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:copycast_app/widgets/load_view.dart';
import 'package:copycast_app/widgets/tv_button.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the detail screen of [item].
void openMediaDetail(BuildContext context, MediaItem item) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => MediaDetailPage(itemId: item.id, title: item.title)),
  );
}

/// One item: its poster, title, year and length, and the Play button, which
/// has the focus. The item is read again from the daemon, so the screen is
/// up to date even when the list was not.
class MediaDetailPage extends StatelessWidget {
  const MediaDetailPage({super.key, required this.itemId, required this.title});

  final int itemId;

  /// Shown in the title bar while the item loads.
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), automaticallyImplyLeading: false),
      body: LoadView<MediaItem>(
        load: () => DaemonScope.of(context).getLibraryItem(itemId),
        builder: (context, item) => _Detail(item: item),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.item});

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final facts = [if (item.year != null) '${item.year}', formatDuration(item.duration)].join('  ·  ');
    return SingleChildScrollView(
      padding: const EdgeInsets.all(48),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MediaPoster(item: item, width: 320),
          const SizedBox(width: 48),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: Text(item.title, style: theme.textTheme.headlineMedium)),
                const SizedBox(height: 16),
                Text(facts, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 48),
                TvButton(
                  label: strings.play,
                  icon: Icons.play_arrow,
                  autofocus: true,
                  onActivate: () => _play(context, strings),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The player comes with issue #35.
  void _play(BuildContext context, AppLocalizations strings) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(strings.playerComingSoon)));
  }
}
