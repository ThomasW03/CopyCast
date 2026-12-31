import 'package:copycast_app/api/json_fields.dart';
import 'package:copycast_app/api/models/collection_kind.dart';

/// A series, an album or a podcast: items of the library grouped under one title.
class Collection {
  const Collection({
    required this.id,
    required this.kind,
    required this.title,
    required this.itemCount,
    this.subtitle,
    this.year,
    this.posterUrl,
    this.seasonCount,
  });

  factory Collection.fromJson(Json json) {
    return Collection(
      id: requireField<int>(json, 'id'),
      kind: CollectionKind.fromWireName(requireField<String>(json, 'kind')),
      title: requireField<String>(json, 'title'),
      itemCount: requireField<int>(json, 'item_count'),
      subtitle: optionalField<String>(json, 'subtitle'),
      year: optionalField<int>(json, 'year'),
      posterUrl: optionalField<String>(json, 'poster_url'),
      seasonCount: optionalField<int>(json, 'season_count'),
    );
  }

  final int id;
  final CollectionKind kind;
  final String title;

  /// The artist of an album, the host of a podcast.
  final String? subtitle;
  final int? year;
  final String? posterUrl;

  /// Series only.
  final int? seasonCount;

  /// The number of items in the whole collection, not only those fetched.
  final int itemCount;
}
