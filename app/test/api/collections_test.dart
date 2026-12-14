import 'package:copycast_app/api/api.dart';
import 'package:copycast_app/api/json_fields.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fixtures.dart';

final _base = Uri.parse('http://127.0.0.1:7878/api/v1');

({DaemonClient client, List<http.Request> seen}) _clientWith(
  Future<http.Response> Function(http.Request request) handler,
) {
  final seen = <http.Request>[];
  final mock = MockClient((request) {
    seen.add(request);
    return handler(request);
  });
  return (client: DaemonClient(baseUrl: _base, httpClient: mock, timeout: const Duration(seconds: 5)), seen: seen);
}

http.Response _json(String fixture, [int status = 200]) {
  return http.Response(readFixtureText(fixture), status, headers: {'content-type': 'application/json'});
}

void main() {
  group('fixtures of contracts/', () {
    test('collection.json gives the series of the mockup', () {
      final series = Collection.fromJson(asObject(readFixture('collection')));

      expect(series.kind, CollectionKind.series);
      expect(series.title, 'Les Guetteurs');
      expect(series.seasonCount, 2);
      expect(series.itemCount, 16);
      expect(series.subtitle, isNull);
    });

    test('collections.json gives a series, an album and a podcast', () {
      final collections = asObjectList(readFixture('collections')).map(Collection.fromJson).toList();

      expect(collections.map((c) => c.kind), [CollectionKind.series, CollectionKind.album, CollectionKind.podcast]);
      expect(collections[1].subtitle, 'Mer Basse');
      expect(collections[1].seasonCount, isNull);
      expect(collections[2].itemCount, 2);
    });

    test('collection-items.json gives the first season, with its numbers and resume position', () {
      final items = asObjectList(readFixture('collection-items')).map(MediaItem.fromJson).toList();

      expect(items.map((item) => item.title), ['Le premier signal', 'La tour nord']);
      expect(items.every((item) => item.collectionId == 10 && item.season == 1), isTrue);
      expect(items.map((item) => item.number), [1, 2]);
      expect(items.first.resumePosition, isNull);
      expect(items.last.resumePosition, const Duration(milliseconds: 83000));
      expect(items.last.addedAt, DateTime.utc(2026, 11, 27, 18));
    });
  });

  group('MediaItem fields of the contract', () {
    test('the new fields may be missing', () {
      final item = MediaItem.fromJson({'id': 9, 'kind': 'movie', 'title': 'x', 'duration_ms': 1});

      expect(item.collectionId, isNull);
      expect(item.season, isNull);
      expect(item.number, isNull);
      expect(item.artist, isNull);
      expect(item.resumePosition, isNull);
      expect(item.addedAt, isNull);
    });

    test('a date that is not a date-time is refused', () {
      expect(
        () => MediaItem.fromJson({'id': 9, 'kind': 'track', 'title': 'x', 'duration_ms': 1, 'added_at': 'soon'}),
        throwsFormatException,
      );
    });

    test('a collection kind outside the contract is refused', () {
      expect(
        () => Collection.fromJson({'id': 1, 'kind': 'movie', 'title': 'x', 'item_count': 1}),
        throwsFormatException,
      );
    });
  });

  group('collections', () {
    test('the list is read, and the kind filter is sent', () async {
      final daemon = _clientWith((_) async => _json('collections'));

      final collections = await daemon.client.listCollections(kind: CollectionKind.album);

      expect(collections.length, 3);
      expect(daemon.seen.single.url.path, '/api/v1/library/collections');
      expect(daemon.seen.single.url.queryParameters, {'kind': 'album'});
    });

    test('one collection is read by its id', () async {
      final daemon = _clientWith((_) async => _json('collection'));

      final series = await daemon.client.getCollection(10);

      expect(series.title, 'Les Guetteurs');
      expect(daemon.seen.single.url.path, '/api/v1/library/collections/10');
    });

    test('the items of a season are asked with the season', () async {
      final daemon = _clientWith((_) async => _json('collection-items'));

      final items = await daemon.client.listCollectionItems(10, season: 1);

      expect(items.length, 2);
      expect(daemon.seen.single.url.path, '/api/v1/library/collections/10/items');
      expect(daemon.seen.single.url.queryParameters, {'season': '1'});
    });

    test('the items of a collection are asked without a query when no season is given', () async {
      final daemon = _clientWith((_) async => _json('collection-items'));

      await daemon.client.listCollectionItems(10);

      expect(daemon.seen.single.url.hasQuery, isFalse);
    });

    test('a season filter on an album is refused by the daemon and reported', () async {
      final daemon = _clientWith(
        (_) async => http.Response('{"code":"invalid_parameter","message":"season only applies to a series"}', 422),
      );

      await expectLater(
        daemon.client.listCollectionItems(11, season: 1),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'invalid_parameter')),
      );
    });
  });

  group('library shelves', () {
    test('the resume shelf, newest first and limited, is asked with its parameters', () async {
      final daemon = _clientWith((_) async => _json('library-items'));

      await daemon.client.listLibraryItems(resume: true, sort: LibrarySort.added, limit: 6);

      expect(daemon.seen.single.url.queryParameters, {'resume': 'true', 'sort': 'added', 'limit': '6'});
    });

    test('without parameters no query is sent', () async {
      final daemon = _clientWith((_) async => _json('library-items'));

      await daemon.client.listLibraryItems();

      expect(daemon.seen.single.url.hasQuery, isFalse);
    });
  });
}
