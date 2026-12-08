import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/api/models/media_kind.dart';
import 'package:copycast_app/features/library/media_format.dart';
import 'package:copycast_app/features/library/media_poster.dart';
import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:copycast_app/theme/tv_theme.dart';
import 'package:material_ui/material_ui.dart';

/// One item of a grid: its cover, which takes the focus, then its title and
/// year. A movie cover has the yellow edge of a video tape case.
class MediaCard extends StatelessWidget {
  const MediaCard({super.key, required this.item, required this.onActivate, this.autofocus = false});

  final MediaItem item;
  final VoidCallback onActivate;
  final bool autofocus;

  static const width = 260.0;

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
          child: MediaPoster(
            item: item,
            width: width,
            edge: item.kind == MediaKind.movie ? VideoClubColors.yellow : null,
          ),
        ),
        // The focusable cover already says the title to screen readers.
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(TvFocusable.borderWidth, 12, TvFocusable.borderWidth, 0),
            child: SizedBox(
              width: width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: theme.textTheme.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (item.year != null)
                    Text(
                      '${item.year}',
                      style: theme.textTheme.bodyLarge!.copyWith(color: theme.colorScheme.onSurfaceVariant),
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
