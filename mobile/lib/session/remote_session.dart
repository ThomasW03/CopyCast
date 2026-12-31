import 'dart:async';

import 'package:copycast_remote/api/api.dart';
import 'package:flutter/foundation.dart';

/// Everything the remote screens show and do, for one paired daemon.
///
/// It reads the playback state and the library, follows the daemon's events,
/// and sends the commands. Screens listen to it and rebuild on change.
class RemoteSession extends ChangeNotifier {
  RemoteSession({
    required this.client,
    required this.events,
    this.skipStep = const Duration(seconds: 10),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final DaemonClient client;
  final EventStream events;

  /// How far the back and forward buttons jump.
  final Duration skipStep;

  final DateTime Function() _clock;
  final _subscriptions = <StreamSubscription<Object?>>[];
  final _items = <int, MediaItem>{};
  Timer? _ticker;
  DateTime _stateReceivedAt = DateTime.fromMillisecondsSinceEpoch(0);
  var _disposed = false;

  PlaybackState? _playback;
  List<MediaItem>? _library;
  DaemonException? _playbackError;
  DaemonException? _libraryError;
  DaemonException? _commandError;

  /// The last state read, or null before the first answer.
  PlaybackState? get playback => _playback;

  /// The library, or null while it loads or when it failed ([libraryError]).
  List<MediaItem>? get library => _library;

  DaemonException? get playbackError => _playbackError;
  DaemonException? get libraryError => _libraryError;

  /// Why the last command failed. Cleared by the next command.
  DaemonException? get commandError => _commandError;

  ConnectionStatus get connection => events.currentStatus;

  /// The media being played, when the library knows it.
  MediaItem? get currentItem {
    final id = _playback?.itemId;
    return id == null ? null : _items[id];
  }

  /// The position now. While playing it moves on from the last state, so the
  /// bar runs between two states sent by the daemon.
  Duration get position {
    final state = _playback;
    if (state == null) return Duration.zero;
    var position = state.position;
    if (state.status == PlaybackStatus.playing) position += _clock().difference(_stateReceivedAt);
    final duration = currentItem?.duration;
    if (duration != null && position > duration) return duration;
    return position.isNegative ? Duration.zero : position;
  }

  /// Starts following the daemon. Call once.
  Future<void> start() async {
    _subscriptions
      ..add(events.status.listen((_) => _notify()))
      ..add(events.events.listen(_onEvent));
    events.start();
    await Future.wait([refreshPlayback(), loadLibrary()]);
  }

  Future<void> refreshPlayback() async {
    try {
      _setPlayback(await client.getPlayback());
      _playbackError = null;
    } on DaemonException catch (error) {
      _playbackError = error;
    }
    await _lookUpCurrentItem();
    _notify();
  }

  Future<void> loadLibrary() async {
    _libraryError = null;
    _notify();
    try {
      final items = await client.listLibraryItems();
      _library = items;
      for (final item in items) {
        _items[item.id] = item;
      }
    } on DaemonException catch (error) {
      _library = null;
      _libraryError = error;
    }
    _notify();
  }

  Future<void> play(MediaItem item) {
    _items[item.id] = item;
    return send(PlayCommand(item.id));
  }

  /// Pauses when playing, resumes when paused. Does nothing when stopped.
  Future<void> togglePause() async {
    switch (_playback?.status) {
      case PlaybackStatus.playing:
        await send(const PauseCommand());
      case PlaybackStatus.paused:
        await send(const ResumeCommand());
      case PlaybackStatus.stopped || null:
        return;
    }
  }

  /// Jumps by [skipStep] times [steps]: negative goes back.
  Future<void> skip(int steps) => seek(position + skipStep * steps);

  Future<void> seek(Duration target) {
    final duration = currentItem?.duration;
    var clamped = target.isNegative ? Duration.zero : target;
    if (duration != null && clamped > duration) clamped = duration;
    return send(SeekCommand(clamped.inMilliseconds));
  }

  Future<void> setVolume(int level) => send(SetVolumeCommand(level.clamp(0, 100)));

  /// Sends [command], then reads the state again so the screen shows what
  /// the daemon really does.
  Future<void> send(PlaybackCommand command) async {
    _commandError = null;
    try {
      await client.sendPlaybackCommand(command);
    } on DaemonException catch (error) {
      _commandError = error;
      _notify();
      return;
    }
    await refreshPlayback();
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(events.stop());
    super.dispose();
  }

  void _onEvent(ServerEvent event) {
    switch (event) {
      case PlaybackStateEvent(:final state):
        _setPlayback(state);
        unawaited(_lookUpCurrentItem().then((_) => _notify()));
        _notify();
      case LibraryUpdatedEvent():
        unawaited(loadLibrary());
      case HelloEvent() || PairingRequestedEvent() || UnknownEvent():
        break;
    }
  }

  void _setPlayback(PlaybackState state) {
    _playback = state;
    _stateReceivedAt = _clock();
    _ticker?.cancel();
    _ticker = state.status == PlaybackStatus.playing
        ? Timer.periodic(const Duration(seconds: 1), (_) => _notify())
        : null;
  }

  /// Reads the item being played when the library did not hold it.
  Future<void> _lookUpCurrentItem() async {
    final id = _playback?.itemId;
    if (id == null || _items.containsKey(id)) return;
    try {
      _items[id] = await client.getLibraryItem(id);
    } on DaemonException {
      // The screen shows the state without a title.
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }
}
