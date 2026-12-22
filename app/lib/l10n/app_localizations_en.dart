// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CopyCast';

  @override
  String get homeTitle => 'CopyCast Video Club';

  @override
  String get sectionMovies => 'Movies';

  @override
  String get sectionSeries => 'Series';

  @override
  String get sectionMusic => 'Music';

  @override
  String get sectionPodcasts => 'Podcasts';

  @override
  String get sectionSettings => 'Settings';

  @override
  String get comingSoon => 'Coming soon.';

  @override
  String get back => 'Back';

  @override
  String get home => 'Home';

  @override
  String get inYourLibrary => 'In your library';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Try again';

  @override
  String get errorUnreachable =>
      'The CopyCast service does not answer. Check that it is running on this computer.';

  @override
  String errorWithCode(String code) {
    return 'Something went wrong ($code).';
  }

  @override
  String get emptySection => 'Nothing on this shelf yet.';

  @override
  String get emptyTape => 'Empty';

  @override
  String get errorUnreachableTitle => 'The CopyCast service does not answer.';

  @override
  String get errorUnreachableHint =>
      'Check that it is running on this computer.';

  @override
  String get resumeShelf => 'Continue watching';

  @override
  String get resumeShelfEmpty => 'Nothing to resume yet.';

  @override
  String get recentShelf => 'New arrivals';

  @override
  String get recentShelfEmpty => 'No new arrivals yet.';

  @override
  String get emptyLibrary => 'The library is empty.';

  @override
  String get search => 'Search';

  @override
  String noResults(String query) {
    return 'No result for “$query”.';
  }

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get playerHint =>
      'OK: play or pause  ·  Left and right: 10 s  ·  Back: leave';

  @override
  String get playerError => 'The media could not be played.';

  @override
  String get soonTape => 'Soon';

  @override
  String get rewinding => 'Rewinding…';

  @override
  String get noSignal => 'No signal';

  @override
  String movieCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movies',
      one: '$count movie',
    );
    return '$_temp0';
  }

  @override
  String episodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes',
      one: '$count episode',
    );
    return '$_temp0';
  }

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracks',
      one: '$count track',
    );
    return '$_temp0';
  }

  @override
  String seasonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seasons',
      one: '$count season',
    );
    return '$_temp0';
  }

  @override
  String seasonTab(int number) {
    return 'Season $number';
  }

  @override
  String seasonEpisode(int season, int number) {
    return 'S$season E$number';
  }
}
