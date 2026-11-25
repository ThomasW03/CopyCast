import 'dart:io';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import 'library_folder.dart';
import 'track_menu.dart';

/// Manual player: pick a movie, play, pause, seek, change audio or subtitles.
class PlayerPage extends StatefulWidget {
  const PlayerPage({super.key, required this.files});

  final List<File> files;

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  final Player _player = Player();
  late final VideoController _controller;
  String? _message;

  @override
  void initState() {
    super.initState();
    // The controller must exist before the first media is opened, or the
    // picture is never shown (the sound still plays).
    _controller = VideoController(_player);
    _player.stream.error.listen((error) => setState(() => _message = error));
    if (widget.files.isNotEmpty) _open(widget.files.first);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _open(File file) async {
    setState(() => _message = null);
    await _player.open(Media(file.path));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.files.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('No movie in demo-library/movies. '
              'Run: python scripts/fetch-demo-library.py --only elephants-dream'),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: _movieMenu()),
      body: Column(children: [
        Expanded(child: Video(controller: _controller)),
        if (_message != null) Text(_message!, style: const TextStyle(color: Colors.redAccent)),
        _Controls(player: _player),
      ]),
    );
  }

  Widget _movieMenu() {
    return DropdownButton<File>(
      value: widget.files.first,
      items: [
        for (final file in widget.files)
          DropdownMenuItem(value: file, child: Text(fileName(file))),
      ],
      onChanged: (file) => file == null ? null : _open(file),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      StreamBuilder<bool>(
        stream: player.stream.playing,
        builder: (context, snapshot) => IconButton(
          tooltip: 'Play or pause',
          icon: Icon(snapshot.data == true ? Icons.pause : Icons.play_arrow),
          onPressed: player.playOrPause,
        ),
      ),
      Expanded(child: _SeekBar(player: player)),
      TrackMenu<AudioTrack>(
        icon: Icons.audiotrack,
        tooltip: 'Audio track',
        tracks: player.stream.tracks.map((tracks) => tracks.audio),
        initial: player.state.tracks.audio,
        label: (track) => describeTrack(track.id, track.title, track.language),
        onSelected: player.setAudioTrack,
      ),
      TrackMenu<SubtitleTrack>(
        icon: Icons.subtitles,
        tooltip: 'Subtitles',
        tracks: player.stream.tracks.map((tracks) => tracks.subtitle),
        initial: player.state.tracks.subtitle,
        label: (track) => describeTrack(track.id, track.title, track.language),
        onSelected: player.setSubtitleTrack,
      ),
    ]);
  }
}

class _SeekBar extends StatelessWidget {
  const _SeekBar({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Duration>(
      stream: player.stream.position,
      builder: (context, snapshot) {
        final total = player.state.duration.inMilliseconds;
        final position = (snapshot.data ?? Duration.zero).inMilliseconds;
        return Slider(
          value: total == 0 ? 0 : position.clamp(0, total).toDouble(),
          max: total == 0 ? 1 : total.toDouble(),
          onChanged: (value) => player.seek(Duration(milliseconds: value.round())),
        );
      },
    );
  }
}
