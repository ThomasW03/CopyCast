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
  String get homeTitle => 'CopyCast Vidéo Club';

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
  String get home => 'Accueil';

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
  String get emptySection => 'Rien sur cette étagère pour l’instant.';

  @override
  String get emptyTape => 'Vide';

  @override
  String get errorUnreachableTitle => 'Le service CopyCast ne répond pas.';

  @override
  String get errorUnreachableHint =>
      'Vérifiez qu’il tourne sur cet ordinateur.';

  @override
  String get resumeShelf => 'À reprendre';

  @override
  String get resumeShelfEmpty => 'Rien à reprendre pour l’instant.';

  @override
  String get recentShelf => 'Nouveautés';

  @override
  String get recentShelfEmpty => 'Pas encore de nouveautés.';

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
  String get pause => 'Pause';

  @override
  String get playerHint =>
      'OK : lecture ou pause  ·  Gauche et droite : 10 s  ·  Retour : quitter';

  @override
  String get playerError => 'Le média n\'a pas pu être lu.';

  @override
  String get soonTape => 'Bientôt';

  @override
  String get rewinding => 'Rembobinage…';

  @override
  String get noSignal => 'Pas de signal';

  @override
  String movieCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count films',
      one: '$count film',
    );
    return '$_temp0';
  }

  @override
  String episodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count épisodes',
      one: '$count épisode',
    );
    return '$_temp0';
  }

  @override
  String trackCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count morceaux',
      one: '$count morceau',
    );
    return '$_temp0';
  }

  @override
  String seasonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saisons',
      one: '$count saison',
    );
    return '$_temp0';
  }

  @override
  String seasonTab(int number) {
    return 'Saison $number';
  }

  @override
  String seasonEpisode(int season, int number) {
    return 'S$season É$number';
  }
}
