import 'dart:async';
import 'dart:convert';

import 'package:copycast_app/api/api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../api/fixtures.dart';

/// A daemon that answers the library routes from [items], by default the
/// contract's example items, and the collection routes from [collections] and
/// [collectionItems], by default the contract's examples. Set [failing] to make
/// it unreachable, or [answer] to hold the answers until it completes.
class FakeDaemon {
  FakeDaemon({List<Object?>? items, List<Object?>? collections, List<Object?>? collectionItems})
    : items = items ?? (readFixture('library-items') as List<Object?>),
      collections = collections ?? (readFixture('collections') as List<Object?>),
      collectionItems = collectionItems ?? (readFixture('collection-items') as List<Object?>);

  List<Object?> items;
  final List<Object?> collections;
  final List<Object?> collectionItems;
  bool failing = false;
  Completer<void>? answer;

  /// The paths asked, in order.
  final requests = <String>[];

  late final DaemonClient client = DaemonClient(
    baseUrl: Uri.parse('http://127.0.0.1:7878/api/v1'),
    httpClient: MockClient(_handle),
  );

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request.url.path);
    await answer?.future;
    if (failing) throw http.ClientException('Connection refused');
    final path = request.url.path;
    final query = request.url.queryParameters;
    if (path.endsWith('/library/items')) return _json(_libraryList(query));
    if (path.endsWith('/library/collections')) {
      final kind = query['kind'];
      return _json([
        for (final c in collections)
          if (kind == null || (c! as Map)['kind'] == kind) c,
      ]);
    }
    final match = RegExp(r'/library/items/(\d+)$').firstMatch(path);
    if (match != null) {
      final id = int.parse(match.group(1)!);
      for (final item in items) {
        if ((item! as Map)['id'] == id) return _json(item);
      }
      return _json({'code': 'not_found', 'message': 'No item $id'}, 404);
    }
    final collection = RegExp(r'/library/collections/(\d+)(/items)?$').firstMatch(path);
    if (collection != null) {
      final id = int.parse(collection.group(1)!);
      final found = [
        for (final c in collections)
          if ((c! as Map)['id'] == id) c,
      ];
      if (found.isEmpty) return _json({'code': 'not_found', 'message': 'No collection $id'}, 404);
      if (collection.group(2) == null) return _json(found.single);
      final season = query['season'];
      return _json([
        for (final item in collectionItems)
          if (_inCollection(item! as Map, id, season)) item,
      ]);
    }
    return _json({'code': 'not_found', 'message': 'No route'}, 404);
  }

  /// The library list, filtered, sorted and limited as the query asks.
  List<Object?> _libraryList(Map<String, String> query) {
    final kind = query['kind'];
    var found = [
      for (final item in items)
        if (kind == null || (item! as Map)['kind'] == kind) item,
    ];
    if (query['resume'] == 'true') {
      found = [
        for (final item in found)
          if ((item! as Map)['resume_position_ms'] != null) item,
      ];
    }
    if (query['sort'] == 'added') found.sort(_newestFirst);
    final limit = int.tryParse(query['limit'] ?? '');
    if (limit != null && found.length > limit) found = found.sublist(0, limit);
    return found;
  }

  /// Whether an item belongs to the collection [id], and to [season] if asked.
  bool _inCollection(Map<Object?, Object?> item, int id, String? season) {
    if (item['collection_id'] != id) return false;
    return season == null || '${item['season']}' == season;
  }

  /// Newest first, the items without a date last.
  int _newestFirst(Object? a, Object? b) {
    final first = (a! as Map)['added_at'] as String?;
    final second = (b! as Map)['added_at'] as String?;
    if (first == null || second == null) return first == null ? (second == null ? 0 : 1) : -1;
    return second.compareTo(first);
  }

  http.Response _json(Object? body, [int status = 200]) {
    return http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});
  }
}
