// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Télécommande CopyCast';

  @override
  String get loading => 'Chargement…';

  @override
  String get retry => 'Réessayer';

  @override
  String get errorUnreachable =>
      'Le media center ne répond pas. Vérifiez que le téléphone et l\'ordinateur sont sur le même réseau Wi-Fi.';

  @override
  String errorWithCode(String code) {
    return 'Une erreur s\'est produite ($code).';
  }

  @override
  String get errorMalformed =>
      'Le media center a envoyé une réponse que l\'application ne comprend pas. Mettez à jour l\'application ou le media center.';

  @override
  String get reconnecting => 'Connexion perdue. Reconnexion…';

  @override
  String get kindMovie => 'Film';

  @override
  String get kindEpisode => 'Épisode';

  @override
  String get kindTrack => 'Musique';

  @override
  String get kindPodcastEpisode => 'Podcast';

  @override
  String get allKinds => 'Tout';

  @override
  String get connectTitle => 'Trouver votre media center';

  @override
  String get connectIntro =>
      'Lancez CopyCast sur l\'ordinateur du salon, sur le même réseau Wi-Fi que ce téléphone.';

  @override
  String get foundOnNetwork => 'Sur ce réseau';

  @override
  String get searching => 'Recherche…';

  @override
  String get nothingFound => 'Aucun media center trouvé.';

  @override
  String get searchAgain => 'Chercher à nouveau';

  @override
  String get enterAddress => 'Ou saisissez son adresse';

  @override
  String get hostLabel => 'Adresse IP ou nom';

  @override
  String get hostInvalid => 'Saisissez une adresse comme 192.168.1.20.';

  @override
  String get portLabel => 'Port';

  @override
  String get portInvalid => 'Saisissez un nombre entre 1 et 65535.';

  @override
  String get connect => 'Se connecter';

  @override
  String get pairTitle => 'Associer ce téléphone';

  @override
  String pairingWith(String address) {
    return 'Media center à l\'adresse $address';
  }

  @override
  String get nameStepIntro =>
      'Choisissez le nom sous lequel le media center affichera ce téléphone.';

  @override
  String get deviceNameLabel => 'Nom de ce téléphone';

  @override
  String get defaultDeviceName => 'Mon téléphone';

  @override
  String get askToPair => 'Afficher le code sur la TV';

  @override
  String get codeStepIntro =>
      'Saisissez le code affiché sur l\'écran du salon.';

  @override
  String codeExpires(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Le code est valable $minutes minutes.',
      one: 'Le code est valable 1 minute.',
    );
    return '$_temp0';
  }

  @override
  String get codeLabel => 'Code';

  @override
  String get pair => 'Associer';

  @override
  String get wrongCode =>
      'Code incorrect ou expiré. Vérifiez l\'écran, ou recommencez.';

  @override
  String get startOver => 'Recommencer';

  @override
  String get remoteTitle => 'Télécommande';

  @override
  String get libraryTitle => 'Bibliothèque';

  @override
  String get forgetTitle => 'Oublier ce media center';

  @override
  String get forgetBody =>
      'Ce téléphone ne le contrôlera plus. Il faudra l\'associer à nouveau.';

  @override
  String get forget => 'Oublier';

  @override
  String get cancel => 'Annuler';

  @override
  String get nothingPlaying => 'Aucune lecture en cours';

  @override
  String get stoppedHint => 'Choisissez un média dans la bibliothèque.';

  @override
  String get unknownMedia => 'Média inconnu';

  @override
  String get statusPlaying => 'En lecture';

  @override
  String get statusPaused => 'En pause';

  @override
  String positionOf(String position, String duration) {
    return '$position sur $duration';
  }

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Reprendre';

  @override
  String skipBack(int seconds) {
    return 'Reculer de $seconds secondes';
  }

  @override
  String skipForward(int seconds) {
    return 'Avancer de $seconds secondes';
  }

  @override
  String get volumeDown => 'Baisser le volume';

  @override
  String get volumeUp => 'Monter le volume';

  @override
  String volumeLevel(int level) {
    return 'Volume $level %';
  }

  @override
  String get emptyLibrary => 'Aucun média ici pour l\'instant.';
}
