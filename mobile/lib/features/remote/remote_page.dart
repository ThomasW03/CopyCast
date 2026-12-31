import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/features/remote/now_playing.dart';
import 'package:copycast_remote/features/remote/position_bar.dart';
import 'package:copycast_remote/features/remote/transport_controls.dart';
import 'package:copycast_remote/features/remote/volume_control.dart';
import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:copycast_remote/session/remote_session.dart';
import 'package:copycast_remote/widgets/error_text.dart';
import 'package:material_ui/material_ui.dart';

/// The remote: what plays on the big screen, and the buttons to drive it.
class RemotePage extends StatelessWidget {
  const RemotePage({super.key, required this.session});

  final RemoteSession session;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context)!;
    final playback = session.playback;
    if (playback == null) {
      final error = session.playbackError;
      if (error != null) return ErrorView(error: error, onRetry: session.refreshPlayback);
      return Center(child: CircularProgressIndicator(semanticsLabel: texts.loading));
    }
    final active = playback.status != PlaybackStatus.stopped;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        NowPlaying(state: playback, item: session.currentItem),
        const SizedBox(height: 24),
        PositionBar(
          position: session.position,
          duration: session.currentItem?.duration,
          enabled: active,
          onSeek: session.seek,
        ),
        const SizedBox(height: 16),
        TransportControls(
          status: playback.status,
          skipSeconds: session.skipStep.inSeconds,
          onTogglePause: session.togglePause,
          onSkip: session.skip,
        ),
        const SizedBox(height: 32),
        VolumeControl(volume: playback.volume, onChanged: session.setVolume),
        if (session.commandError case final error?) ...[
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              describeError(texts, error),
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ],
    );
  }
}
