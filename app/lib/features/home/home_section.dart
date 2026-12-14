import 'package:copycast_app/api/models/collection_kind.dart';
import 'package:copycast_app/api/models/media_kind.dart';
import 'package:copycast_app/l10n/app_localizations.dart';

/// The entries of the home screen, in display order.
enum HomeSection {
  movies(MediaKind.movie, null),
  series(MediaKind.episode, CollectionKind.series),
  music(MediaKind.track, CollectionKind.album),
  podcasts(MediaKind.podcastEpisode, CollectionKind.podcast),
  settings(null, null);

  const HomeSection(this.kind, this.collectionKind);

  /// The media the section shows on the home shelves, or null for a section
  /// that is not a list.
  final MediaKind? kind;

  /// The collections the section lists as cards, when it lists them: a series
  /// is opened from its card, an album or a podcast too. Null for a section
  /// that lists the media itself.
  final CollectionKind? collectionKind;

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
