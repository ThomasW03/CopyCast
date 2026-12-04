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
  String get homeTitle => 'Library';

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
  String get emptySection => 'Nothing here yet.';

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
  String get playerComingSoon => 'The player is coming soon.';
}
