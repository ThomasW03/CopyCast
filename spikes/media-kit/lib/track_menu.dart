import 'package:flutter/material.dart';

/// Short text for an audio or subtitle track: "2 French (Stereo)".
String describeTrack(String id, String? title, String? language) {
  final parts = [id, language, title].whereType<String>().where((part) => part.isNotEmpty);
  return parts.join(' ');
}

/// A button that lists the tracks of a player and reports the chosen one.
class TrackMenu<T> extends StatelessWidget {
  const TrackMenu({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.tracks,
    required this.initial,
    required this.label,
    required this.onSelected,
  });

  final IconData icon;
  final String tooltip;
  final Stream<List<T>> tracks;
  final List<T> initial;
  final String Function(T track) label;
  final void Function(T track) onSelected;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<T>>(
      stream: tracks,
      initialData: initial,
      builder: (context, snapshot) => PopupMenuButton<T>(
        tooltip: tooltip,
        icon: Icon(icon),
        onSelected: onSelected,
        itemBuilder: (context) => [
          for (final track in snapshot.data ?? <T>[])
            PopupMenuItem(value: track, child: Text(label(track))),
        ],
      ),
    );
  }
}
