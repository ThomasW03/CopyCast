import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The name of [kind] shown to the user.
String mediaKindLabel(AppLocalizations texts, MediaKind kind) {
  return switch (kind) {
    MediaKind.movie => texts.kindMovie,
    MediaKind.episode => texts.kindEpisode,
    MediaKind.track => texts.kindTrack,
    MediaKind.podcastEpisode => texts.kindPodcastEpisode,
  };
}

IconData mediaKindIcon(MediaKind kind) {
  return switch (kind) {
    MediaKind.movie => Icons.movie_outlined,
    MediaKind.episode => Icons.tv,
    MediaKind.track => Icons.music_note_outlined,
    MediaKind.podcastEpisode => Icons.podcasts,
  };
}

/// "Movie · 2008", or the kind alone when the year is unknown.
String mediaSubtitle(AppLocalizations texts, MediaItem item) {
  final kind = mediaKindLabel(texts, item.kind);
  return item.year == null ? kind : '$kind · ${item.year}';
}
