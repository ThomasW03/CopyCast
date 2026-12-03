import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The entries of the home screen, in display order.
enum HomeSection {
  movies(Icons.movie_outlined),
  series(Icons.tv_outlined),
  music(Icons.music_note_outlined),
  podcasts(Icons.podcasts_outlined),
  settings(Icons.settings_outlined);

  const HomeSection(this.icon);

  final IconData icon;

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
