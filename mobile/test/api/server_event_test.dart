import 'package:copycast_remote/api/api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hello carries the daemon version', () {
    final event = ServerEvent.fromJson({'type': 'hello', 'version': '0.1.0'});

    expect(event, isA<HelloEvent>().having((e) => e.version, 'version', '0.1.0'));
  });

  test('playback.state carries the playback state', () {
    final event = ServerEvent.fromJson({
      'type': 'playback.state',
      'status': 'paused',
      'item_id': 3,
      'position_ms': 1200,
      'volume': 55,
    });

    expect(event, isA<PlaybackStateEvent>());
    final state = (event as PlaybackStateEvent).state;
    expect(state.status, PlaybackStatus.paused);
    expect(state.itemId, 3);
    expect(state.volume, 55);
  });

  test('library.updated has no content', () {
    expect(ServerEvent.fromJson({'type': 'library.updated'}), isA<LibraryUpdatedEvent>());
  });

  test('pairing.requested carries the code to show', () {
    final event = ServerEvent.fromJson({
      'type': 'pairing.requested',
      'request_id': 'req_demo',
      'device_name': 'Pixel 8',
      'code': '482913',
    });

    expect(event, isA<PairingRequestedEvent>());
    final pairing = event as PairingRequestedEvent;
    expect(pairing.deviceName, 'Pixel 8');
    expect(pairing.code, '482913');
  });

  test('an unknown type is kept, not refused', () {
    final event = ServerEvent.fromJson({'type': 'queue.changed', 'size': 2});

    expect(event, isA<UnknownEvent>().having((e) => e.type, 'type', 'queue.changed'));
  });

  test('a known event with a missing field is refused', () {
    expect(() => ServerEvent.fromJson({'type': 'hello'}), throwsFormatException);
  });

  test('a message without a type is refused', () {
    expect(() => ServerEvent.fromJson({'version': '0.1.0'}), throwsFormatException);
  });
}
