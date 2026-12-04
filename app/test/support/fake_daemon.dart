import 'dart:async';
import 'dart:convert';

import 'package:copycast_app/api/api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../api/fixtures.dart';

/// A daemon that answers the library routes from [items], by default the
/// contract's example items. Set [failing] to make it unreachable, or
/// [answer] to hold the answers until it completes.
class FakeDaemon {
  FakeDaemon({List<Object?>? items}) : items = items ?? (readFixture('library-items') as List<Object?>);

  List<Object?> items;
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
    if (path.endsWith('/library/items')) {
      final kind = request.url.queryParameters['kind'];
      final found = [for (final item in items) if (kind == null || (item! as Map)['kind'] == kind) item];
      return _json(found);
    }
    final match = RegExp(r'/library/items/(\d+)$').firstMatch(path);
    if (match != null) {
      final id = int.parse(match.group(1)!);
      for (final item in items) {
        if ((item! as Map)['id'] == id) return _json(item);
      }
      return _json({'code': 'not_found', 'message': 'No item $id'}, 404);
    }
    return _json({'code': 'not_found', 'message': 'No route'}, 404);
  }

  http.Response _json(Object? body, [int status = 200]) {
    return http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});
  }
}
