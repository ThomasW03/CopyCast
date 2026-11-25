import 'dart:async';
import 'dart:io';

import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import 'library_folder.dart';

const _pseudoTracks = {'auto', 'no'};

/// Plays one movie and reports what worked: first frame, playback, seek,
/// pause, audio tracks, subtitles and the decoder in use.
Future<Map<String, Object?>> probeMovie(File movie, File subtitles) async {
  final player = Player();
  final controller = VideoController(player);
  final errors = <String>[];
  final errorSubscription = player.stream.error.listen(errors.add);
  try {
    final result = <String, Object?>{'file': fileName(movie)};
    await player.open(Media(movie.path));
    result['firstFrameMs'] = await _firstFrameMs(controller);
    result['plays'] = await _until(() => player.state.position >= const Duration(seconds: 2));
    result['errors'] = errors;
    if (result['plays'] != true) return result;
    result['durationSeconds'] = player.state.duration.inSeconds;
    result['size'] = '${player.state.width}x${player.state.height}';
    result['seeks'] = await _seeksToMiddle(player);
    result['pauses'] = await _pauses(player);
    result['audioTracks'] = _audioTrackCount(player);
    result['subtitleShown'] = await _showsSubtitles(player, subtitles);
    result['videoFormat'] = await _property(player, 'video-format');
    result['audioCodec'] = await _property(player, 'audio-codec-name');
    result['hwdec'] = await _property(player, 'hwdec-current');
    result['errors'] = errors;
    return result;
  } finally {
    await errorSubscription.cancel();
    await player.dispose();
  }
}

/// Writes a one-cue subtitle file that lasts ten hours.
File writeSampleSubtitles() {
  final file = File('${Directory.systemTemp.path}/copycast-spike.srt');
  file.writeAsStringSync('1\n00:00:00,000 --> 10:00:00,000\nSpike subtitle\n');
  return file;
}

Future<int?> _firstFrameMs(VideoController controller) async {
  final clock = Stopwatch()..start();
  try {
    await controller.waitUntilFirstFrameRendered.timeout(const Duration(seconds: 30));
    return clock.elapsedMilliseconds;
  } on TimeoutException {
    return null;
  }
}

Future<bool> _seeksToMiddle(Player player) async {
  final target = player.state.duration ~/ 2;
  await player.seek(target);
  return _until(() {
    final position = player.state.position;
    return position >= target - const Duration(seconds: 1) &&
        position <= target + const Duration(seconds: 10);
  });
}

Future<bool> _pauses(Player player) async {
  await player.pause();
  await Future<void>.delayed(const Duration(milliseconds: 500));
  final before = player.state.position;
  await Future<void>.delayed(const Duration(seconds: 1));
  final moved = (player.state.position - before).abs();
  return moved < const Duration(milliseconds: 300);
}

int _audioTrackCount(Player player) {
  return player.state.tracks.audio.where((track) => !_pseudoTracks.contains(track.id)).length;
}

Future<bool> _showsSubtitles(Player player, File subtitles) async {
  await player.setSubtitleTrack(SubtitleTrack.uri(subtitles.path, title: 'spike'));
  await player.play();
  await Future<void>.delayed(const Duration(seconds: 2));
  final text = await _property(player, 'sub-text');
  return text != null && text.contains('Spike subtitle');
}

Future<String?> _property(Player player, String name) async {
  try {
    final value = await (player.platform as dynamic).getProperty(name);
    return value is String && value.isNotEmpty ? value : null;
  } catch (_) {
    return null;
  }
}

/// Polls [condition] every 100 ms until it holds or [timeout] passes.
Future<bool> _until(bool Function() condition,
    {Duration timeout = const Duration(seconds: 20)}) async {
  final clock = Stopwatch()..start();
  while (clock.elapsed < timeout) {
    if (condition()) return true;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  return false;
}
