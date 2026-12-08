import 'package:copycast_app/api/models/media_kind.dart';
import 'package:copycast_app/l10n/app_localizations.dart';

/// The entries of the home screen, in display order.
enum HomeSection {
  movies(MediaKind.movie),
  series(MediaKind.episode),
  music(MediaKind.track),
  podcasts(MediaKind.podcastEpisode),
  settings(null);

  const HomeSection(this.kind);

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
