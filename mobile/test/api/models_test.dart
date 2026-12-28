import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/api/json_fields.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  group('fixtures of contracts/', () {
    test('library-items.json gives three movies', () {
      final items = asObjectList(readFixture('library-items')).map(MediaItem.fromJson).toList();

      expect(items.map((item) => item.title), ['Big Buck Bunny', 'Sintel', 'Tears of Steel']);
      expect(items.every((item) => item.kind == MediaKind.movie), isTrue);
      expect(items.first.year, 2008);
      expect(items.first.duration, const Duration(milliseconds: 596000));
      expect(items.first.posterUrl, isNull);
    });

    test('library-item.json gives one movie', () {
      final item = MediaItem.fromJson(asObject(readFixture('library-item')));

      expect(item.id, 1);
      expect(item.title, 'Big Buck Bunny');
    });

    test('queue.json gives the next movies', () {
      final queue = asObjectList(readFixture('queue')).map(MediaItem.fromJson).toList();

      expect(queue.map((item) => item.id), [2, 3]);
    });

    test('playback-state.json gives a playing state', () {
      final state = PlaybackState.fromJson(asObject(readFixture('playback-state')));

      expect(state.status, PlaybackStatus.playing);
      expect(state.itemId, 1);
      expect(state.position, const Duration(milliseconds: 83000));
      expect(state.volume, 60);
    });

    test('pairing-request.json gives a request that expires', () {
      final request = PairingRequest.fromJson(asObject(readFixture('pairing-request')));

      expect(request.requestId, 'req_demo');
      expect(request.expiresInSeconds, 120);
    });

    test('pairing-token.json gives a token', () {
      final token = PairingToken.fromJson(asObject(readFixture('pairing-token')));

      expect(token.token, isNotEmpty);
    });
  });

  group('MediaItem', () {
    test('year and poster may be missing', () {
      final item = MediaItem.fromJson({'id': 9, 'kind': 'track', 'title': 'Song', 'duration_ms': 1000});

      expect(item.year, isNull);
      expect(item.posterUrl, isNull);
    });

    test('a kind outside the contract is refused', () {
      expect(
        () => MediaItem.fromJson({'id': 9, 'kind': 'game', 'title': 'x', 'duration_ms': 1}),
        throwsFormatException,
      );
    });

    test('a missing title is refused', () {
      expect(() => MediaItem.fromJson({'id': 9, 'kind': 'movie', 'duration_ms': 1}), throwsFormatException);
    });

    test('a field of the wrong type is refused', () {
      expect(
        () => MediaItem.fromJson({'id': '9', 'kind': 'movie', 'title': 'x', 'duration_ms': 1}),
        throwsFormatException,
      );
    });
  });

  group('PlaybackState', () {
    test('the position defaults to zero and the item to null', () {
      final state = PlaybackState.fromJson({'status': 'stopped', 'volume': 30});

      expect(state.positionMs, 0);
      expect(state.itemId, isNull);
    });

    test('a status outside the contract is refused', () {
      expect(() => PlaybackState.fromJson({'status': 'buffering', 'volume': 30}), throwsFormatException);
    });
  });

  group('PlaybackCommand', () {
    test('each command is sent with its action', () {
      expect(const PlayCommand(2).toJson(), {'action': 'play', 'item_id': 2});
      expect(const PauseCommand().toJson(), {'action': 'pause'});
      expect(const ResumeCommand().toJson(), {'action': 'resume'});
      expect(const SeekCommand(5000).toJson(), {'action': 'seek', 'position_ms': 5000});
      expect(const SetVolumeCommand(40).toJson(), {'action': 'set_volume', 'level': 40});
    });
  });

  group('DaemonAddress', () {
    test('the default port is the one the daemon uses without options', () {
      const address = DaemonAddress(host: '192.168.1.20');

      expect(address.apiUri.toString(), 'http://192.168.1.20:7878/api/v1');
      expect(address.eventsUri.toString(), 'ws://192.168.1.20:7878/api/v1/ws');
    });

    test('another host and port are used for both addresses', () {
      const address = DaemonAddress(host: '192.168.1.20', port: 9000);

      expect(address.apiUri.toString(), 'http://192.168.1.20:9000/api/v1');
      expect(address.eventsUri.toString(), 'ws://192.168.1.20:9000/api/v1/ws');
    });
  });
}
