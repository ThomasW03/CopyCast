import 'package:copycast_app/api/json_fields.dart';
import 'package:copycast_app/api/models/playback_state.dart';

/// A message pushed by the daemon on the WebSocket. The `type` field selects
/// the subclass; the shapes are in `contracts/events.schema.json`.
sealed class ServerEvent {
  const ServerEvent();

  /// Throws a [FormatException] when a known event has the wrong shape.
  /// An event of a type this app does not know becomes an [UnknownEvent], so
  /// a newer daemon does not break an older app.
  factory ServerEvent.fromJson(Json json) {
    final type = requireField<String>(json, 'type');
    return switch (type) {
      'hello' => HelloEvent(requireField<String>(json, 'version')),
      'playback.state' => PlaybackStateEvent(PlaybackState.fromJson(json)),
      'library.updated' => const LibraryUpdatedEvent(),
      'pairing.requested' => PairingRequestedEvent.fromJson(json),
      _ => UnknownEvent(type, json),
    };
  }
}

/// Sent once, right after the connection opens.
final class HelloEvent extends ServerEvent {
  const HelloEvent(this.version);

  final String version;
}

/// The playback state changed.
final class PlaybackStateEvent extends ServerEvent {
  const PlaybackStateEvent(this.state);

  final PlaybackState state;
}

/// A scan added, changed or removed media: the library should be read again.
final class LibraryUpdatedEvent extends ServerEvent {
  const LibraryUpdatedEvent();
}

/// A device asks to pair: the screen shows [code] so the user can type it on
/// the device.
final class PairingRequestedEvent extends ServerEvent {
  const PairingRequestedEvent({
    required this.requestId,
    required this.deviceName,
    required this.code,
  });

  factory PairingRequestedEvent.fromJson(Json json) {
    return PairingRequestedEvent(
      requestId: requireField<String>(json, 'request_id'),
      deviceName: requireField<String>(json, 'device_name'),
      code: requireField<String>(json, 'code'),
    );
  }

  final String requestId;
  final String deviceName;
  final String code;
}

/// An event whose type is not in this version of the contract.
final class UnknownEvent extends ServerEvent {
  const UnknownEvent(this.type, this.json);

  final String type;
  final Json json;
}
