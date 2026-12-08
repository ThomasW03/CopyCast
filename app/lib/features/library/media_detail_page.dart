import 'dart:math' as math;

import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/api/models/media_kind.dart';
import 'package:copycast_app/daemon_scope.dart';
import 'package:copycast_app/features/home/media_shelf.dart';
import 'package:copycast_app/features/library/media_format.dart';
import 'package:copycast_app/features/library/media_poster.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:copycast_app/theme/tv_theme.dart';
import 'package:copycast_app/widgets/load_view.dart';
import 'package:copycast_app/widgets/tv_button.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the detail screen of [item].
void openMediaDetail(BuildContext context, MediaItem item) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => MediaDetailPage(itemId: item.id)),
  );
}

/// One item standing on a shelf, with its title, year and length, and the
/// Play button, which has the focus. The item is read again from the daemon,
/// so the screen is up to date even when the list was not.
class MediaDetailPage extends StatelessWidget {
  const MediaDetailPage({super.key, required this.itemId});

  final int itemId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
    return LayoutBuilder(
      builder: (context, constraints) {
        // The cover and the plank keep their place on any screen height.
        final coverHeight = math.min(690.0, constraints.maxHeight * 0.64);
        final coverTop = constraints.maxHeight * 0.13;
        final plankTop = coverTop + coverHeight;
        return Stack(
          children: [
            // A movie stands above the counter of the shop.
            if (item.kind == MediaKind.movie)
              Positioned(
                top: plankTop,
                bottom: 0,
                left: 0,
                right: 0,
                child: const ColoredBox(color: VideoClubColors.surface),
              ),
            Positioned(top: plankTop, left: 60, right: 60, child: const ShelfPlank()),
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.fromLTRB(160, coverTop, 96, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.kind == MediaKind.movie) _Spine(title: item.title, height: coverHeight),
                    MediaPoster(item: item, width: coverHeight * 2 / 3),
                    const SizedBox(width: 90),
                    Expanded(
                      child: SizedBox(
                        height: coverHeight,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(top: 60, bottom: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(header: true, child: Text(item.title, style: theme.textTheme.headlineMedium)),
                              const SizedBox(height: 16),
                              Text(
                                facts,
                                style: theme.textTheme.bodyLarge!.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              ),
                              const SizedBox(height: 48),
                              Padding(
                                // Room for the zoom of the focused button.
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: TvButton(
                                  label: strings.play,
                                  autofocus: true,
                                  onActivate: () => _play(context, strings),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// The player comes with issue #35.
  void _play(BuildContext context, AppLocalizations strings) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(strings.playerComingSoon)));
  }
}

/// The side of a video tape case, with the title read from bottom to top.
class _Spine extends StatelessWidget {
  const _Spine({required this.title, required this.height});

  final String title;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 90,
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(color: VideoClubColors.red, borderRadius: BorderRadius.circular(6)),
        child: RotatedBox(
          quarterTurns: 3,
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 48, color: VideoClubColors.paper),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
