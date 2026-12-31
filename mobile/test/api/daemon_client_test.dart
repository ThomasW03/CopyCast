import 'dart:async';
import 'dart:convert';

import 'package:copycast_remote/api/api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/fixtures.dart';

final _base = Uri.parse('http://127.0.0.1:7878/api/v1');

/// A client whose daemon is [handler]. The last request is kept in [seen].
({DaemonClient client, List<http.Request> seen}) _clientWith(
  Future<http.Response> Function(http.Request request) handler, {
  String? token,
  Duration timeout = const Duration(seconds: 5),
}) {
  final seen = <http.Request>[];
  final mock = MockClient((request) {
    seen.add(request);
    return handler(request);
  });
  return (client: DaemonClient(baseUrl: _base, token: token, httpClient: mock, timeout: timeout), seen: seen);
}

http.Response _json(String fixture, [int status = 200]) {
  return http.Response(readFixtureText(fixture), status, headers: {'content-type': 'application/json'});
}

void main() {
  group('reading', () {
    test('health reads the version and the uptime', () async {
      final daemon = _clientWith((_) async => http.Response('{"version":"0.1.0","uptime_seconds":12}', 200));

      final health = await daemon.client.health();

      expect(health.version, '0.1.0');
      expect(health.uptimeSeconds, 12);
      expect(daemon.seen.single.url.toString(), 'http://127.0.0.1:7878/api/v1/health');
    });

    test('the library is read from the fixture', () async {
      final daemon = _clientWith((_) async => _json('library-items'));

      final items = await daemon.client.listLibraryItems();

      expect(items.map((item) => item.title), ['Big Buck Bunny', 'Sintel', 'Tears of Steel']);
    });

    test('the kind filter is sent in the query', () async {
      final daemon = _clientWith((_) async => _json('library-items'));

      await daemon.client.listLibraryItems(kind: MediaKind.podcastEpisode);

      expect(daemon.seen.single.url.queryParameters, {'kind': 'podcast_episode'});
    });

    test('one item is read by its id', () async {
      final daemon = _clientWith((_) async => _json('library-item'));

      final item = await daemon.client.getLibraryItem(1);

      expect(item.title, 'Big Buck Bunny');
      expect(daemon.seen.single.url.path, '/api/v1/library/items/1');
    });

    test('the playback state and the queue are read from the fixtures', () async {
      final playback = _clientWith((_) async => _json('playback-state'));
      final queue = _clientWith((_) async => _json('queue'));

      expect((await playback.client.getPlayback()).status, PlaybackStatus.playing);
      expect((await queue.client.getQueue()).length, 2);
    });
  });

  group('writing', () {
    test('a command is posted as JSON with its action', () async {
      final daemon = _clientWith((_) async => http.Response('', 202));

      await daemon.client.sendPlaybackCommand(const SeekCommand(9000));

      final request = daemon.seen.single;
      expect(request.method, 'POST');
      expect(request.url.path, '/api/v1/playback/commands');
      expect(request.headers['Content-Type'], contains('application/json'));
      expect(jsonDecode(request.body), {'action': 'seek', 'position_ms': 9000});
    });

    test('a pairing request sends the device name', () async {
      final daemon = _clientWith((_) async => _json('pairing-request', 201));

      final request = await daemon.client.createPairingRequest('Pixel 8');

      expect(request.requestId, 'req_demo');
      expect(jsonDecode(daemon.seen.single.body), {'device_name': 'Pixel 8'});
    });

    test('a pairing is confirmed with the code and gives a token', () async {
      final daemon = _clientWith((_) async => _json('pairing-token'));

      final token = await daemon.client.confirmPairingRequest('req_demo', '482913');

      expect(token.token, isNotEmpty);
      expect(daemon.seen.single.url.path, '/api/v1/pairing/requests/req_demo/confirm');
      expect(jsonDecode(daemon.seen.single.body), {'code': '482913'});
    });
  });

  group('token', () {
    test('no Authorization header is sent before pairing', () async {
      final daemon = _clientWith((_) async => _json('queue'));

      await daemon.client.getQueue();

      expect(daemon.seen.single.headers.containsKey('Authorization'), isFalse);
    });

    test('the token is sent as a bearer token once it is set', () async {
      final daemon = _clientWith((_) async => _json('queue'), token: 'abc');

      await daemon.client.getQueue();

      expect(daemon.seen.single.headers['Authorization'], 'Bearer abc');
    });
  });

  group('errors', () {
    test('an error body of the contract becomes an ApiException', () async {
      final daemon = _clientWith((_) async => http.Response('{"code":"not_found","message":"No item 9"}', 404));

      await expectLater(
        daemon.client.getLibraryItem(9),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'status', 404)
              .having((e) => e.code, 'code', 'not_found')
              .having((e) => e.message, 'message', 'No item 9'),
        ),
      );
    });

    test('a plain text error body is kept as the message', () async {
      final daemon = _clientWith((_) async => http.Response('Failed to parse the request body', 422));

      await expectLater(
        daemon.client.sendPlaybackCommand(const PauseCommand()),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'status', 422)
              .having((e) => e.code, 'code', 'unknown')
              .having((e) => e.message, 'message', 'Failed to parse the request body'),
        ),
      );
    });

    test('an empty error body falls back to the reason of the status', () async {
      final daemon = _clientWith((_) async => http.Response('', 500, reasonPhrase: 'Internal Server Error'));

      await expectLater(
        daemon.client.getQueue(),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Internal Server Error')),
      );
    });

    test('a daemon that cannot be reached becomes a ConnectionException', () async {
      final daemon = _clientWith((_) async => throw http.ClientException('Connection refused'));

      await expectLater(daemon.client.health(), throwsA(isA<ConnectionException>()));
    });

    test('a daemon that does not answer in time becomes a ConnectionException', () async {
      final daemon = _clientWith((_) => Completer<http.Response>().future, timeout: const Duration(milliseconds: 50));

      await expectLater(daemon.client.health(), throwsA(isA<ConnectionException>()));
    });

    test('an answer that is not JSON becomes a MalformedResponseException', () async {
      final daemon = _clientWith((_) async => http.Response('<html>oops</html>', 200));

      await expectLater(daemon.client.getQueue(), throwsA(isA<MalformedResponseException>()));
    });

    test('an answer that breaks the contract becomes a MalformedResponseException', () async {
      final daemon = _clientWith((_) async => http.Response('[{"id":1}]', 200));

      await expectLater(daemon.client.getQueue(), throwsA(isA<MalformedResponseException>()));
    });
  });
}
