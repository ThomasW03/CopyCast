import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/api/models/media_kind.dart';
import 'package:material_ui/material_ui.dart';

/// The poster of an item, or an icon of its kind when it has none or the
/// image cannot be loaded. Screen readers skip it: the card says the title.
class MediaPoster extends StatelessWidget {
  const MediaPoster({super.key, required this.item, required this.width, this.aspectRatio = 2 / 3, this.edge});

  final MediaItem item;
  final double width;

  /// Width over height: 2:3 for a movie poster, 1 for a record sleeve.
  final double aspectRatio;

  /// Colour of a stripe along the left side, or null for none.
  final Color? edge;

  double get height => width / aspectRatio;

  @override
  Widget build(BuildContext context) {
    final url = item.posterUrl;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (url == null)
                _placeholder(context)
              else
                Image.network(url, fit: BoxFit.cover, errorBuilder: (context, _, _) => _placeholder(context)),
              if (edge != null)
                Positioned(top: 0, bottom: 0, left: 0, width: width / 24, child: ColoredBox(color: edge!)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: Icon(_icon(item.kind), size: width / 3),
    );
  }
}

IconData _icon(MediaKind kind) {
  return switch (kind) {
    MediaKind.movie => Icons.movie_outlined,
    MediaKind.episode => Icons.tv_outlined,
    MediaKind.track => Icons.music_note_outlined,
    MediaKind.podcastEpisode => Icons.podcasts_outlined,
  };
}
