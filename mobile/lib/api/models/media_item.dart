import 'package:copycast_remote/api/json_fields.dart';
import 'package:copycast_remote/api/models/media_kind.dart';

/// One movie, episode, track or podcast episode of the library.
class MediaItem {
  const MediaItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.durationMs,
    this.year,
    this.posterUrl,
  });

  factory MediaItem.fromJson(Json json) {
    return MediaItem(
      id: requireField<int>(json, 'id'),
      kind: MediaKind.fromWireName(requireField<String>(json, 'kind')),
      title: requireField<String>(json, 'title'),
      year: optionalField<int>(json, 'year'),
      durationMs: requireField<int>(json, 'duration_ms'),
      posterUrl: optionalField<String>(json, 'poster_url'),
    );
  }

  final int id;
  final MediaKind kind;
  final String title;
  final int? year;
  final int durationMs;
  final String? posterUrl;

  Duration get duration => Duration(milliseconds: durationMs);
}
