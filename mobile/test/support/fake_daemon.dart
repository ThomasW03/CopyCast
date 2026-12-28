import 'dart:async';
import 'dart:convert';

import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/api/event_connection.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fixtures.dart';

/// A daemon that answers every route of the contract from the fixtures.
///
/// Change [playback] to set what `GET /playback` answers, [failing] to make it
/// unreachable, or [pairingCode] to choose the code it accepts.
class FakeDaemon {
  FakeDaemon() : items = readFixture('library-items')! as List<Object?>;

  List<Object?> items;
  Object? playback = readFixture('playback-state');
  bool failing = false;
  String pairingCode = '482913';

  /// The bodies of the playback commands received, in order.
  final commands = <Object?>[];

  /// Every request received, in order.
  final requests = <http.Request>[];

  /// The WebSockets opened, the last one is the live one.
  final links = <FakeEventLink>[];

  DaemonClient client(DaemonAddress address, {String? token}) {
    return DaemonClient(baseUrl: address.apiUri, token: token, httpClient: MockClient(_handle));
  }

  EventStream events(DaemonAddress address) {
    return EventStream(url: address.eventsUri, connector: (_) => _connect(), delay: Future<void>.delayed);
  }

  /// Sends a WebSocket message, as the daemon would.
  void push(Object? event) => links.last.send(jsonEncode(event));

  FakeEventLink _connect() {
    final link = FakeEventLink();
    links.add(link);
    return link;
  }

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    if (failing) throw http.ClientException('Connection refused');
    final path = request.url.path.replaceFirst('/api/v1', '');
    if (path == '/health') return _json({'version': '0.1.0', 'uptime_seconds': 3});
    if (path == '/library/items') return _json(_filtered(request.url.queryParameters['kind']));
    if (path == '/playback') return _json(playback);
    if (path == '/queue') return _json(readFixture('queue'));
    if (path == '/playback/commands') {
      commands.add(jsonDecode(request.body));
      return http.Response('', 202);
    }
    if (path == '/pairing/requests') return _json(readFixture('pairing-request'), 201);
    if (path.endsWith('/confirm')) {
      final code = (jsonDecode(request.body) as Map)['code'];
      if (code != pairingCode) return _json({'code': 'wrong_code', 'message': 'Wrong code'}, 403);
      return _json(readFixture('pairing-token'));
    }
    final item = RegExp(r'^/library/items/(\d+)$').firstMatch(path);
    if (item != null) {
      final id = int.parse(item.group(1)!);
      for (final found in items) {
        if ((found! as Map)['id'] == id) return _json(found);
      }
      return _json({'code': 'not_found', 'message': 'No item $id'}, 404);
    }
    return _json({'code': 'not_found', 'message': 'No route'}, 404);
  }

  List<Object?> _filtered(String? kind) {
    return [
      for (final item in items)
        if (kind == null || (item! as Map)['kind'] == kind) item,
    ];
  }

  http.Response _json(Object? body, [int status = 200]) {
    return http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});
  }
}

/// A WebSocket that is open at once and sends what the test gives it.
class FakeEventLink implements EventConnection {
  final _messages = StreamController<String>.broadcast();

  @override
  Future<void> get ready => Future.value();

  @override
  Stream<String> get messages => _messages.stream;

  void send(String message) => _messages.add(message);

  @override
  Future<void> close() => _messages.close();
}
