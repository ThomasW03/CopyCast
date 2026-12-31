import 'package:copycast_app/api/models/collection.dart';
import 'package:copycast_app/api/models/collection_kind.dart';
import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/api/models/media_kind.dart';
import 'package:copycast_app/l10n/app_localizations.dart';

/// The shape a collection is drawn with: a series stands as a stack of cases,
/// an album as a record and a podcast as a cassette.
MediaKind shapeOf(CollectionKind kind) {
  return switch (kind) {
    CollectionKind.series => MediaKind.episode,
    CollectionKind.album => MediaKind.track,
    CollectionKind.podcast => MediaKind.podcastEpisode,
  };
}

/// A collection as an item, so that a cover can draw it. Only its title, its
/// year and its shape are read; the duration is not shown.
MediaItem coverOf(Collection collection) {
  return MediaItem(
    id: collection.id,
    kind: shapeOf(collection.kind),
    title: collection.title,
    year: collection.year,
    durationMs: 0,
    posterUrl: collection.posterUrl,
  );
}

/// The line under a collection, for example "2 seasons  ·  16 episodes".
String collectionDetail(AppLocalizations strings, Collection collection) {
  return [
    if (collection.subtitle != null) collection.subtitle!,
    if (collection.seasonCount != null) strings.seasonCount(collection.seasonCount!),
    switch (collection.kind) {
      CollectionKind.series || CollectionKind.podcast => strings.episodeCount(collection.itemCount),
      CollectionKind.album => strings.trackCount(collection.itemCount),
    },
  ].join('  ·  ');
}
