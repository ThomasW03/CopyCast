import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/session/remote_session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_daemon.dart';

const _address = DaemonAddress(host: '192.168.1.20');

/// A session over [daemon], whose clock the test moves with [now].
({RemoteSession session, void Function(Duration) advance}) _sessionOver(FakeDaemon daemon) {
  var now = DateTime(2026, 12, 28, 20);
  final session = RemoteSession(
    client: daemon.client(_address, token: 'abc'),
    events: daemon.events(_address),
    clock: () => now,
  );
  return (session: session, advance: (by) => now = now.add(by));
}

void main() {
  late FakeDaemon daemon;

  setUp(() => daemon = FakeDaemon());

  test('start reads the playback state, the library and the item playing', () async {
    final (:session, advance: _) = _sessionOver(daemon);

    await session.start();

    expect(session.playback?.status, PlaybackStatus.playing);
    expect(session.library?.length, 3);
    expect(session.currentItem?.title, 'Big Buck Bunny');
    session.dispose();
  });

  test('the token is sent with every request', () async {
    final (:session, advance: _) = _sessionOver(daemon);

    await session.start();

    expect(daemon.requests.map((r) => r.headers['Authorization']).toSet(), {'Bearer abc'});
    session.dispose();
  });

  test('the position moves on while playing, and stops at the end', () async {
    final (:session, :advance) = _sessionOver(daemon);
    await session.start();

    advance(const Duration(seconds: 7));
    expect(session.position, const Duration(seconds: 90));

    advance(const Duration(hours: 1));
    expect(session.position, const Duration(milliseconds: 596000));
    session.dispose();
  });

  test('the position does not move while paused', () async {
    daemon.playback = {'status': 'paused', 'item_id': 1, 'position_ms': 5000, 'volume': 60};
    final (:session, :advance) = _sessionOver(daemon);
    await session.start();

    advance(const Duration(seconds: 30));

    expect(session.position, const Duration(seconds: 5));
    session.dispose();
  });

  test('toggling pauses when playing and resumes when paused', () async {
    final (:session, advance: _) = _sessionOver(daemon);
    await session.start();

    await session.togglePause();
    daemon.playback = {'status': 'paused', 'item_id': 1, 'position_ms': 5000, 'volume': 60};
    await session.refreshPlayback();
    await session.togglePause();

    expect(daemon.commands, [
      {'action': 'pause'},
      {'action': 'resume'},
    ]);
    session.dispose();
  });

  test('toggling does nothing when stopped', () async {
    daemon.playback = {'status': 'stopped', 'volume': 60};
    final (:session, advance: _) = _sessionOver(daemon);
    await session.start();

    await session.togglePause();

    expect(daemon.commands, isEmpty);
    session.dispose();
  });

  test('skipping seeks by ten seconds and never before the start', () async {
    daemon.playback = {'status': 'paused', 'item_id': 1, 'position_ms': 4000, 'volume': 60};
    final (:session, advance: _) = _sessionOver(daemon);
    await session.start();

    await session.skip(1);
    await session.skip(-1);

    expect(daemon.commands, [
      {'action': 'seek', 'position_ms': 14000},
      {'action': 'seek', 'position_ms': 0},
    ]);
    session.dispose();
  });

  test('a seek past the end is held at the end', () async {
    final (:session, advance: _) = _sessionOver(daemon);
    await session.start();

    await session.seek(const Duration(hours: 2));

    expect(daemon.commands.single, {'action': 'seek', 'position_ms': 596000});
    session.dispose();
  });

  test('play and volume send their commands', () async {
    final (:session, advance: _) = _sessionOver(daemon);
    await session.start();

    await session.play(session.library![1]);
    await session.setVolume(120);

    expect(daemon.commands, [
      {'action': 'play', 'item_id': 2},
      {'action': 'set_volume', 'level': 100},
    ]);
    session.dispose();
  });

  test('a playback.state event replaces the state', () async {
    final (:session, advance: _) = _sessionOver(daemon);
    await session.start();
    await pumpEventQueue();

    daemon.push({'type': 'playback.state', 'status': 'paused', 'item_id': 3, 'position_ms': 1000, 'volume': 20});
    await pumpEventQueue();

    expect(session.playback?.status, PlaybackStatus.paused);
    expect(session.playback?.volume, 20);
    expect(session.currentItem?.title, 'Tears of Steel');
    session.dispose();
  });

  test('a library.updated event reads the library again', () async {
    final (:session, advance: _) = _sessionOver(daemon);
    await session.start();
    await pumpEventQueue();
    daemon.items = [daemon.items.first];

    daemon.push({'type': 'library.updated'});
    await pumpEventQueue();

    expect(session.library?.length, 1);
    session.dispose();
  });

  test('an unreachable daemon is reported, not thrown', () async {
    daemon.failing = true;
    final (:session, advance: _) = _sessionOver(daemon);

    await session.start();
    await session.togglePause();

    expect(session.playbackError, isA<ConnectionException>());
    expect(session.libraryError, isA<ConnectionException>());
    session.dispose();
  });

  test('a refused command is kept in commandError', () async {
    final (:session, advance: _) = _sessionOver(daemon);
    await session.start();
    daemon.failing = true;

    await session.setVolume(10);

    expect(session.commandError, isA<ConnectionException>());
    session.dispose();
  });
}
