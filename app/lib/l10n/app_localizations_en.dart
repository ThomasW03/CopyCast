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
}
