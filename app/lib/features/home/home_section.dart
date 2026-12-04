import 'package:copycast_app/api/models/media_kind.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The entries of the home screen, in display order.
enum HomeSection {
  movies(Icons.movie_outlined, MediaKind.movie),
  series(Icons.tv_outlined, MediaKind.episode),
  music(Icons.music_note_outlined, MediaKind.track),
  podcasts(Icons.podcasts_outlined, MediaKind.podcastEpisode),
  settings(Icons.settings_outlined, null);

  const HomeSection(this.icon, this.kind);

  final IconData icon;

  /// The media the section lists, or null for a section that is not a list.
  final MediaKind? kind;

  /// The name shown and read aloud, in the user's language.
  String label(AppLocalizations strings) {
    return switch (this) {
      HomeSection.movies => strings.sectionMovies,
      HomeSection.series => strings.sectionSeries,
      HomeSection.music => strings.sectionMusic,
      HomeSection.podcasts => strings.sectionPodcasts,
      HomeSection.settings => strings.sectionSettings,
    };
  }
}
