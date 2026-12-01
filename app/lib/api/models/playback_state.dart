import 'package:copycast_app/api/json_fields.dart';

/// Whether something is playing.
enum PlaybackStatus {
  stopped('stopped'),
  playing('playing'),
  paused('paused');

  const PlaybackStatus(this.wireName);

  /// The value sent and received over the API.
  final String wireName;

  /// Throws a [FormatException] for a status the contract does not list.
  static PlaybackStatus fromWireName(String name) {
    for (final status in values) {
      if (status.wireName == name) return status;
    }
    throw FormatException('Unknown playback status "$name"');
  }
}

/// What the player is doing right now.
class PlaybackState {
  const PlaybackState({
    required this.status,
    required this.volume,
    this.itemId,
    this.positionMs = 0,
  });

  /// Reads the body of `GET /playback`. The `playback.state` event has the
  /// same fields, so it is read with this too.
  factory PlaybackState.fromJson(Json json) {
    return PlaybackState(
      status: PlaybackStatus.fromWireName(requireField<String>(json, 'status')),
      itemId: optionalField<int>(json, 'item_id'),
      positionMs: optionalField<int>(json, 'position_ms') ?? 0,
      volume: requireField<int>(json, 'volume'),
    );
  }

  final PlaybackStatus status;

  /// The media being played, or null when stopped.
  final int? itemId;
  final int positionMs;

  /// From 0 to 100.
  final int volume;

  Duration get position => Duration(milliseconds: positionMs);
}
