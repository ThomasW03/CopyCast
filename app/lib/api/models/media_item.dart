import 'package:copycast_app/api/json_fields.dart';
import 'package:copycast_app/api/models/media_kind.dart';

/// One movie, episode, track or podcast episode of the library.
class MediaItem {
  const MediaItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.durationMs,
    this.year,
    this.posterUrl,
    this.collectionId,
    this.season,
    this.number,
    this.artist,
    this.resumePositionMs,
    this.addedAt,
  });

  factory MediaItem.fromJson(Json json) {
    return MediaItem(
      id: requireField<int>(json, 'id'),
      kind: MediaKind.fromWireName(requireField<String>(json, 'kind')),
      title: requireField<String>(json, 'title'),
      year: optionalField<int>(json, 'year'),
      durationMs: requireField<int>(json, 'duration_ms'),
      posterUrl: optionalField<String>(json, 'poster_url'),
      collectionId: optionalField<int>(json, 'collection_id'),
      season: optionalField<int>(json, 'season'),
      number: optionalField<int>(json, 'number'),
      artist: optionalField<String>(json, 'artist'),
      resumePositionMs: optionalField<int>(json, 'resume_position_ms'),
      addedAt: optionalDateTime(json, 'added_at'),
    );
  }

  final int id;
  final MediaKind kind;
  final String title;
  final int? year;
  final int durationMs;
  final String? posterUrl;

  /// The series, album or podcast this item belongs to.
  final int? collectionId;

  /// Series episodes only.
  final int? season;

  /// Position in its season, its album or its podcast.
  final int? number;

  /// Tracks only.
  final String? artist;

  /// Where playback stopped. Null when never started or finished.
  final int? resumePositionMs;

  final DateTime? addedAt;

  Duration get duration => Duration(milliseconds: durationMs);

  Duration? get resumePosition {
    final milliseconds = resumePositionMs;
    return milliseconds == null ? null : Duration(milliseconds: milliseconds);
  }
}
