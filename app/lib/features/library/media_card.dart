import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/features/library/media_cover.dart';
import 'package:copycast_app/features/library/media_format.dart';
import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:copycast_app/theme/tv_theme.dart';
import 'package:material_ui/material_ui.dart';

/// One item of a grid: its cover, which takes the focus, then its title and
/// year. A movie cover has the yellow edge of a video tape case.
class MediaCard extends StatelessWidget {
  const MediaCard({super.key, required this.item, required this.onActivate, this.autofocus = false, this.subtitle});

  final MediaItem item;
  final VoidCallback onActivate;
  final bool autofocus;

  /// The line under the title, in place of the year. A collection says how
  /// much it holds, for example "2 seasons · 16 episodes".
  final String? subtitle;

  static const width = 260.0;

  String? get _detail => subtitle ?? (item.year == null ? null : '${item.year}');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TvFocusable(
          label: mediaLabel(item),
          autofocus: autofocus,
          onActivate: onActivate,
          child: MediaCover(
            item: item,
            width: MediaCover.widthFor(item.kind, width),
            edge: VideoClubColors.yellow,
          ),
        ),
        // The focusable cover already says the title to screen readers.
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(TvFocusable.borderWidth, 12, TvFocusable.borderWidth, 0),
            child: SizedBox(
              width: MediaCover.outerWidthFor(item.kind, width),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: theme.textTheme.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (_detail != null)
                    Text(
                      _detail!,
                      style: theme.textTheme.bodyLarge!.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
