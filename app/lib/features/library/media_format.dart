import 'package:copycast_app/api/models/media_item.dart';

/// A length as read on a screen: "1 h 39 min", "9 min" or "45 s".
String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  if (hours > 0) return minutes == 0 ? '$hours h' : '$hours h $minutes min';
  if (minutes > 0) return '$minutes min';
  return '${duration.inSeconds} s';
}

/// What a screen reader says for an item: its title, then its year.
String mediaLabel(MediaItem item) {
  return item.year == null ? item.title : '${item.title}, ${item.year}';
}
