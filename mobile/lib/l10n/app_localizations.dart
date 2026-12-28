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

  /// Name of the application.
  ///
  /// In en, this message translates to:
  /// **'CopyCast Remote'**
  String get appTitle;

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
  /// **'The media center does not answer. Check that the phone and the computer are on the same Wi-Fi network.'**
  String get errorUnreachable;

  /// Shown when the daemon answered with an error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String errorWithCode(String code);

  /// Shown when the answer does not match the contract.
  ///
  /// In en, this message translates to:
  /// **'The media center sent an answer this app does not understand. Update the app or the media center.'**
  String get errorMalformed;

  /// Banner shown while the live link with the daemon is down.
  ///
  /// In en, this message translates to:
  /// **'Connection lost. Reconnecting…'**
  String get reconnecting;

  /// Kind of media: a movie.
  ///
  /// In en, this message translates to:
  /// **'Movie'**
  String get kindMovie;

  /// Kind of media: a TV episode.
  ///
  /// In en, this message translates to:
  /// **'Episode'**
  String get kindEpisode;

  /// Kind of media: a music track.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get kindTrack;

  /// Kind of media: a podcast episode.
  ///
  /// In en, this message translates to:
  /// **'Podcast'**
  String get kindPodcastEpisode;

  /// Filter chip that shows every kind of media.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allKinds;

  /// Title of the first screen.
  ///
  /// In en, this message translates to:
  /// **'Find your media center'**
  String get connectTitle;

  /// Explanation at the top of the first screen.
  ///
  /// In en, this message translates to:
  /// **'Start CopyCast on the computer of the living room, on the same Wi-Fi network as this phone.'**
  String get connectIntro;

  /// Heading of the list of media centers found.
  ///
  /// In en, this message translates to:
  /// **'On this network'**
  String get foundOnNetwork;

  /// Shown while the network is searched.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get searching;

  /// Shown when the network search found nothing.
  ///
  /// In en, this message translates to:
  /// **'No media center found.'**
  String get nothingFound;

  /// Button that searches the network again.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get searchAgain;

  /// Heading of the form to type the address.
  ///
  /// In en, this message translates to:
  /// **'Or enter its address'**
  String get enterAddress;

  /// Label of the address field.
  ///
  /// In en, this message translates to:
  /// **'IP address or name'**
  String get hostLabel;

  /// Error under an invalid address.
  ///
  /// In en, this message translates to:
  /// **'Enter an address such as 192.168.1.20.'**
  String get hostInvalid;

  /// Label of the port field.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get portLabel;

  /// Error under an invalid port.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 to 65535.'**
  String get portInvalid;

  /// Button that checks the address and goes on to pairing.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// Title of the pairing screen.
  ///
  /// In en, this message translates to:
  /// **'Pair this phone'**
  String get pairTitle;

  /// Shows which daemon the phone pairs with.
  ///
  /// In en, this message translates to:
  /// **'Media center at {address}'**
  String pairingWith(String address);

  /// Explanation of the first pairing step.
  ///
  /// In en, this message translates to:
  /// **'Choose the name the media center will show for this phone.'**
  String get nameStepIntro;

  /// Label of the device name field.
  ///
  /// In en, this message translates to:
  /// **'Name of this phone'**
  String get deviceNameLabel;

  /// Name proposed for the phone.
  ///
  /// In en, this message translates to:
  /// **'My phone'**
  String get defaultDeviceName;

  /// Button that asks the daemon to pair.
  ///
  /// In en, this message translates to:
  /// **'Show the code on the TV'**
  String get askToPair;

  /// Explanation of the second pairing step.
  ///
  /// In en, this message translates to:
  /// **'Type the code shown on the living-room screen.'**
  String get codeStepIntro;

  /// How long the code can be used.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, one{The code is valid for 1 minute.} other{The code is valid for {minutes} minutes.}}'**
  String codeExpires(int minutes);

  /// Label of the code field.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get codeLabel;

  /// Button that confirms the code.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get pair;

  /// Shown when the daemon refuses the code.
  ///
  /// In en, this message translates to:
  /// **'Wrong or expired code. Check the screen, or start over.'**
  String get wrongCode;

  /// Button that goes back to the first pairing step.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startOver;

  /// Tab and title of the remote screen.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get remoteTitle;

  /// Tab and title of the library screen.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// Button and dialog title to unpair.
  ///
  /// In en, this message translates to:
  /// **'Forget this media center'**
  String get forgetTitle;

  /// Explanation in the unpair dialog.
  ///
  /// In en, this message translates to:
  /// **'This phone will no longer control it. You will have to pair it again.'**
  String get forgetBody;

  /// Confirms the unpairing.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get forget;

  /// Closes a dialog without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Title shown when the player is stopped.
  ///
  /// In en, this message translates to:
  /// **'Nothing is playing'**
  String get nothingPlaying;

  /// Hint shown when the player is stopped.
  ///
  /// In en, this message translates to:
  /// **'Choose a media in the library.'**
  String get stoppedHint;

  /// Title shown when the media playing is not in the library.
  ///
  /// In en, this message translates to:
  /// **'Unknown media'**
  String get unknownMedia;

  /// Status of the player.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get statusPlaying;

  /// Status of the player.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// Read by screen readers on the position bar.
  ///
  /// In en, this message translates to:
  /// **'{position} of {duration}'**
  String positionOf(String position, String duration);

  /// Button that pauses.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// Button that resumes.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// Button that seeks back.
  ///
  /// In en, this message translates to:
  /// **'Back {seconds} seconds'**
  String skipBack(int seconds);

  /// Button that seeks forward.
  ///
  /// In en, this message translates to:
  /// **'Forward {seconds} seconds'**
  String skipForward(int seconds);

  /// Button that lowers the volume.
  ///
  /// In en, this message translates to:
  /// **'Volume down'**
  String get volumeDown;

  /// Button that raises the volume.
  ///
  /// In en, this message translates to:
  /// **'Volume up'**
  String get volumeUp;

  /// Read by screen readers on the volume slider.
  ///
  /// In en, this message translates to:
  /// **'Volume {level}%'**
  String volumeLevel(int level);

  /// Shown when the library, or the filter, has no media.
  ///
  /// In en, this message translates to:
  /// **'No media here yet.'**
  String get emptyLibrary;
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
