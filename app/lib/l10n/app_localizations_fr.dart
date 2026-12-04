// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'CopyCast';

  @override
  String get homeTitle => 'Bibliothèque';

  @override
  String get sectionMovies => 'Films';

  @override
  String get sectionSeries => 'Séries';

  @override
  String get sectionMusic => 'Musique';

  @override
  String get sectionPodcasts => 'Podcasts';

  @override
  String get sectionSettings => 'Réglages';

  @override
  String get comingSoon => 'Bientôt disponible.';

  @override
  String get back => 'Retour';

  @override
  String get inYourLibrary => 'Dans votre bibliothèque';

  @override
  String get loading => 'Chargement…';

  @override
  String get retry => 'Réessayer';

  @override
  String get errorUnreachable =>
      'Le service CopyCast ne répond pas. Vérifiez qu’il tourne sur cet ordinateur.';

  @override
  String errorWithCode(String code) {
    return 'Une erreur est survenue ($code).';
  }

  @override
  String get emptySection => 'Rien ici pour l’instant.';

  @override
  String get emptyLibrary => 'La bibliothèque est vide.';

  @override
  String get search => 'Rechercher';

  @override
  String noResults(String query) {
    return 'Aucun résultat pour « $query ».';
  }

  @override
  String get play => 'Lire';

  @override
  String get playerComingSoon => 'Le lecteur arrive bientôt.';
}
