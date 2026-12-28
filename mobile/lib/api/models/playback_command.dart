import 'package:copycast_remote/api/json_fields.dart';

/// A command sent to the player through the daemon.
///
/// [toJson] gives the body of `POST /playback/commands`: the `action` field
/// selects the command.
sealed class PlaybackCommand {
  const PlaybackCommand();

  Json toJson();
}

/// Start playing a media of the library.
final class PlayCommand extends PlaybackCommand {
  const PlayCommand(this.itemId);

  final int itemId;

  @override
  Json toJson() => {'action': 'play', 'item_id': itemId};
}

final class PauseCommand extends PlaybackCommand {
  const PauseCommand();

  @override
  Json toJson() => {'action': 'pause'};
}

final class ResumeCommand extends PlaybackCommand {
  const ResumeCommand();

  @override
  Json toJson() => {'action': 'resume'};
}

/// Jump to a position of the current media.
final class SeekCommand extends PlaybackCommand {
  const SeekCommand(this.positionMs);

  final int positionMs;

  @override
  Json toJson() => {'action': 'seek', 'position_ms': positionMs};
}

/// Set the volume, from 0 to 100.
final class SetVolumeCommand extends PlaybackCommand {
  const SetVolumeCommand(this.level);

  final int level;

  @override
  Json toJson() => {'action': 'set_volume', 'level': level};
}
