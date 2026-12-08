import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/api/models/media_kind.dart';
import 'package:copycast_app/features/library/covers/podcast_cassette.dart';
import 'package:copycast_app/features/library/covers/series_stack.dart';
import 'package:copycast_app/features/library/covers/vinyl_sleeve.dart';
import 'package:copycast_app/features/library/media_poster.dart';
import 'package:material_ui/material_ui.dart';

/// The object that stands for an item, one shape per kind: a video case for a
/// movie, a stack of cases for a series, a record for music and a cassette for
/// a podcast. [width] is the width of its main part.
class MediaCover extends StatelessWidget {
  const MediaCover({super.key, required this.item, required this.width, this.edge, this.pulledOut = 0.2});

  final MediaItem item;
  final double width;

  /// The coloured edge of a movie case, or null for none.
  final Color? edge;

  /// How far a record sticks out of its sleeve.
  final double pulledOut;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: switch (item.kind) {
        MediaKind.movie => MediaPoster(item: item, width: width, edge: edge),
        MediaKind.episode => SeriesStack(item: item, width: width),
        MediaKind.track => VinylSleeve(item: item, side: width, pulledOut: pulledOut),
        MediaKind.podcastEpisode => PodcastCassette(item: item, width: width),
      },
    );
  }

  /// The width given to a cover, in a grid, from the width of a movie case.
  static double widthFor(MediaKind kind, double movie) {
    return switch (kind) {
      MediaKind.movie => movie,
      MediaKind.episode => movie * 0.92,
      MediaKind.track => movie * 0.92,
      MediaKind.podcastEpisode => movie * 1.5,
    };
  }

  /// The height of the object in a grid or on a shelf.
  static double heightFor(MediaKind kind, double movie) {
    final width = widthFor(kind, movie);
    return switch (kind) {
      MediaKind.movie || MediaKind.episode => width * 3 / 2,
      MediaKind.track => width,
      MediaKind.podcastEpisode => width * 5 / 8,
    };
  }

  /// The full width of the object, with what sticks out of it.
  static double outerWidthFor(MediaKind kind, double movie) {
    final width = widthFor(kind, movie);
    return switch (kind) {
      MediaKind.movie || MediaKind.podcastEpisode => width,
      MediaKind.episode => width * 12 / 11,
      MediaKind.track => width * 1.2,
    };
  }
}
