import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// Name of the application, shown in the window title.
  ///
  /// In en, this message translates to:
  /// **'CopyCast'**
  String get appTitle;

  /// Title of the home screen.
  ///
  /// In en, this message translates to:
  /// **'CopyCast Video Club'**
  String get homeTitle;

  /// Home section that lists the movies.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get sectionMovies;

  /// Home section that lists the TV series.
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get sectionSeries;

  /// Home section that lists the music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get sectionMusic;

  /// Home section that lists the podcasts.
  ///
  /// In en, this message translates to:
  /// **'Podcasts'**
  String get sectionPodcasts;

  /// Home section that opens the settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get sectionSettings;

  /// Shown on a section that is not built yet.
  ///
  /// In en, this message translates to:
  /// **'Coming soon.'**
  String get comingSoon;

  /// Button that returns to the previous screen.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Button that returns to the home screen.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// Heading of the row of media on the home screen.
  ///
  /// In en, this message translates to:
  /// **'In your library'**
  String get inYourLibrary;

  /// Read by screen readers while data loads.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// Button that loads the data again after an error.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// Shown when the daemon cannot be reached.
  ///
  /// In en, this message translates to:
  /// **'The CopyCast service does not answer. Check that it is running on this computer.'**
  String get errorUnreachable;

  /// Shown when the daemon answered with an error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String errorWithCode(String code);

  /// Shown on a section with no media.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this shelf yet.'**
  String get emptySection;

  /// Word on the cassette drawn when the library is empty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get emptyTape;

  /// Title on the home screen when the daemon cannot be reached.
  ///
  /// In en, this message translates to:
  /// **'The CopyCast service does not answer.'**
  String get errorUnreachableTitle;

  /// Explanation under errorUnreachableTitle.
  ///
  /// In en, this message translates to:
  /// **'Check that it is running on this computer.'**
  String get errorUnreachableHint;

  /// Heading of the shelf of media to resume.
  ///
  /// In en, this message translates to:
  /// **'Continue watching'**
  String get resumeShelf;

  /// Shown on the empty shelf of media to resume.
  ///
  /// In en, this message translates to:
  /// **'Nothing to resume yet.'**
  String get resumeShelfEmpty;

  /// Heading of the shelf of recently added media.
  ///
  /// In en, this message translates to:
  /// **'New arrivals'**
  String get recentShelf;

  /// Shown on the empty shelf of recently added media.
  ///
  /// In en, this message translates to:
  /// **'No new arrivals yet.'**
  String get recentShelfEmpty;

  /// Shown on the home screen when the library has no media.
  ///
  /// In en, this message translates to:
  /// **'The library is empty.'**
  String get emptyLibrary;

  /// Label of the search box.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// Shown when the search finds nothing.
  ///
  /// In en, this message translates to:
  /// **'No result for “{query}”.'**
  String noResults(String query);

  /// Button that plays the media.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// Label shown while the media is playing, to pause it.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// Keys of the remote, shown under the player.
  ///
  /// In en, this message translates to:
  /// **'OK: play or pause  ·  Left and right: 10 s  ·  Back: leave'**
  String get playerHint;

  /// Shown in the player when the media cannot be opened or played.
  ///
  /// In en, this message translates to:
  /// **'The media could not be played.'**
  String get playerError;

  /// Word on the cassette drawn on an empty section.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get soonTape;

  /// Shown under the cassette while data loads.
  ///
  /// In en, this message translates to:
  /// **'Rewinding…'**
  String get rewinding;

  /// Title of the screen shown when the daemon cannot be reached.
  ///
  /// In en, this message translates to:
  /// **'No signal'**
  String get noSignal;

  /// Number of movies in a grid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} movie} other{{count} movies}}'**
  String movieCount(int count);

  /// Number of series or podcast episodes in a grid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} episode} other{{count} episodes}}'**
  String episodeCount(int count);

  /// Number of music tracks in a grid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} track} other{{count} tracks}}'**
  String trackCount(int count);

  /// Number of seasons of a series, on its card and its screen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} season} other{{count} seasons}}'**
  String seasonCount(int count);

  /// Label of the tab that chooses a season of a series.
  ///
  /// In en, this message translates to:
  /// **'Season {number}'**
  String seasonTab(int number);

  /// Season and position of an episode, shown on its detail screen.
  ///
  /// In en, this message translates to:
  /// **'S{season} E{number}'**
  String seasonEpisode(int season, int number);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
