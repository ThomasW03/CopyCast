import 'dart:async';

import 'package:copycast_app/api/daemon_client.dart';
import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/features/library/media_format.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// How far the left and right keys move the picture.
const seekStep = Duration(seconds: 10);

/// Plays one media item of the library, full screen, with the remote control.
///
/// Select (or OK) toggles play and pause, left and right seek, and back leaves
/// the screen through the app's back action. Playback starts at the resume
/// position when the item has one.
class PlayerPage extends StatefulWidget {
  const PlayerPage({super.key, required this.item, required this.client});

  final MediaItem item;

  /// Gives the address and the token of the file.
  final DaemonClient client;

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  late final Player _player;
  late final VideoController _video;
  final List<StreamSubscription<Object?>> _subscriptions = [];

  bool _playing = false;
  bool _buffering = true;
  bool _failed = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    // The controller must exist before the first media is opened: created later,
    // the sound plays and the picture never appears (ADR 0001, spike result).
    _player = Player();
    _video = VideoController(_player);

    _subscriptions
      ..add(_player.stream.playing.listen((playing) => setState(() => _playing = playing)))
      ..add(_player.stream.buffering.listen((buffering) => setState(() => _buffering = buffering)))
      ..add(_player.stream.position.listen((position) => setState(() => _position = position)))
      ..add(_player.stream.duration.listen((duration) => setState(() => _duration = duration)))
      ..add(_player.stream.error.listen((_) => setState(() => _failed = true)));

    final item = widget.item;
    unawaited(
      _player.open(
        Media(
          widget.client.streamUri(item.id).toString(),
          httpHeaders: widget.client.mediaHeaders,
          start: item.resumePosition,
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    unawaited(_player.dispose());
    super.dispose();
  }

  void _seekBy(Duration step) {
    final target = _position + step;
    final clamped = target < Duration.zero
        ? Duration.zero
        : (_duration > Duration.zero && target > _duration ? _duration : target);
    unawaited(_player.seek(clamped));
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      _seekBy(-seekStep);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _seekBy(seekStep);
    } else if (key == LogicalKeyboardKey.mediaPlayPause) {
      unawaited(_player.playOrPause());
    } else if (key == LogicalKeyboardKey.mediaPlay) {
      unawaited(_player.play());
    } else if (key == LogicalKeyboardKey.mediaPause) {
      unawaited(_player.pause());
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Actions(
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            unawaited(_player.playOrPause());
            return null;
          },
        ),
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: ColoredBox(
          color: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Video(controller: _video, controls: null),
              if (_failed)
                Center(
                  child: Text(strings.playerError, style: theme.textTheme.headlineSmall),
                )
              else if (_buffering)
                const Center(child: CircularProgressIndicator()),
              Positioned(
                left: 60,
                right: 60,
                bottom: 40,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(widget.item.title, style: theme.textTheme.headlineSmall),
                        const SizedBox(height: 8),
                        Text(
                          '${_playing ? strings.pause : strings.play}  ·  '
                          '${formatDuration(_position)} / ${formatDuration(_duration)}',
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 12),
                        Text(strings.playerHint, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
