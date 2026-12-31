import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Back, play or pause, and forward.
class TransportControls extends StatelessWidget {
  const TransportControls({
    super.key,
    required this.status,
    required this.skipSeconds,
    required this.onTogglePause,
    required this.onSkip,
  });

  final PlaybackStatus status;
  final int skipSeconds;
  final VoidCallback onTogglePause;

  /// Called with -1 to go back, 1 to go forward.
  final ValueChanged<int> onSkip;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context)!;
    final active = status != PlaybackStatus.stopped;
    final playing = status == PlaybackStatus.playing;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.filledTonal(
          iconSize: 32,
          icon: const Icon(Icons.replay_10),
          tooltip: texts.skipBack(skipSeconds),
          onPressed: active ? () => onSkip(-1) : null,
        ),
        const SizedBox(width: 24),
        IconButton.filled(
          iconSize: 56,
          icon: Icon(playing ? Icons.pause : Icons.play_arrow),
          tooltip: playing ? texts.pause : texts.resume,
          onPressed: active ? onTogglePause : null,
        ),
        const SizedBox(width: 24),
        IconButton.filledTonal(
          iconSize: 32,
          icon: const Icon(Icons.forward_10),
          tooltip: texts.skipForward(skipSeconds),
          onPressed: active ? () => onSkip(1) : null,
        ),
      ],
    );
  }
}
