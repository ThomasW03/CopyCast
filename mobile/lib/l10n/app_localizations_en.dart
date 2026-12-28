// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CopyCast Remote';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Try again';

  @override
  String get errorUnreachable =>
      'The media center does not answer. Check that the phone and the computer are on the same Wi-Fi network.';

  @override
  String errorWithCode(String code) {
    return 'Something went wrong ($code).';
  }

  @override
  String get errorMalformed =>
      'The media center sent an answer this app does not understand. Update the app or the media center.';

  @override
  String get reconnecting => 'Connection lost. Reconnecting…';

  @override
  String get kindMovie => 'Movie';

  @override
  String get kindEpisode => 'Episode';

  @override
  String get kindTrack => 'Music';

  @override
  String get kindPodcastEpisode => 'Podcast';

  @override
  String get allKinds => 'All';

  @override
  String get connectTitle => 'Find your media center';

  @override
  String get connectIntro =>
      'Start CopyCast on the computer of the living room, on the same Wi-Fi network as this phone.';

  @override
  String get foundOnNetwork => 'On this network';

  @override
  String get searching => 'Searching…';

  @override
  String get nothingFound => 'No media center found.';

  @override
  String get searchAgain => 'Search again';

  @override
  String get enterAddress => 'Or enter its address';

  @override
  String get hostLabel => 'IP address or name';

  @override
  String get hostInvalid => 'Enter an address such as 192.168.1.20.';

  @override
  String get portLabel => 'Port';

  @override
  String get portInvalid => 'Enter a number from 1 to 65535.';

  @override
  String get connect => 'Connect';

  @override
  String get pairTitle => 'Pair this phone';

  @override
  String pairingWith(String address) {
    return 'Media center at $address';
  }

  @override
  String get nameStepIntro =>
      'Choose the name the media center will show for this phone.';

  @override
  String get deviceNameLabel => 'Name of this phone';

  @override
  String get defaultDeviceName => 'My phone';

  @override
  String get askToPair => 'Show the code on the TV';

  @override
  String get codeStepIntro => 'Type the code shown on the living-room screen.';

  @override
  String codeExpires(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'The code is valid for $minutes minutes.',
      one: 'The code is valid for 1 minute.',
    );
    return '$_temp0';
  }

  @override
  String get codeLabel => 'Code';

  @override
  String get pair => 'Pair';

  @override
  String get wrongCode =>
      'Wrong or expired code. Check the screen, or start over.';

  @override
  String get startOver => 'Start over';

  @override
  String get remoteTitle => 'Remote';

  @override
  String get libraryTitle => 'Library';

  @override
  String get forgetTitle => 'Forget this media center';

  @override
  String get forgetBody =>
      'This phone will no longer control it. You will have to pair it again.';

  @override
  String get forget => 'Forget';

  @override
  String get cancel => 'Cancel';

  @override
  String get nothingPlaying => 'Nothing is playing';

  @override
  String get stoppedHint => 'Choose a media in the library.';

  @override
  String get unknownMedia => 'Unknown media';

  @override
  String get statusPlaying => 'Playing';

  @override
  String get statusPaused => 'Paused';

  @override
  String positionOf(String position, String duration) {
    return '$position of $duration';
  }

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String skipBack(int seconds) {
    return 'Back $seconds seconds';
  }

  @override
  String skipForward(int seconds) {
    return 'Forward $seconds seconds';
  }

  @override
  String get volumeDown => 'Volume down';

  @override
  String get volumeUp => 'Volume up';

  @override
  String volumeLevel(int level) {
    return 'Volume $level%';
  }

  @override
  String get emptyLibrary => 'No media here yet.';
}
