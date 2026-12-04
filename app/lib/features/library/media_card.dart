import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/features/library/media_format.dart';
import 'package:copycast_app/features/library/media_poster.dart';
import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:material_ui/material_ui.dart';

/// One item of a grid or a row: its poster, title and year.
class MediaCard extends StatelessWidget {
  const MediaCard({super.key, required this.item, required this.onActivate, this.autofocus = false});

  final MediaItem item;
  final VoidCallback onActivate;
  final bool autofocus;

  static const width = 240.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TvFocusable(
      label: mediaLabel(item),
      autofocus: autofocus,
      onActivate: onActivate,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MediaPoster(item: item, width: width),
              const SizedBox(height: 12),
              Text(item.title, style: theme.textTheme.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
              if (item.year != null) Text('${item.year}', style: theme.textTheme.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}
