import 'dart:async';

import 'package:copycast_app/api/api.dart';
import 'package:copycast_app/api/event_connection.dart';
import 'package:flutter_test/flutter_test.dart';

/// A connection driven by the test: it sends what the test gives it.
class _FakeConnection implements EventConnection {
  _FakeConnection({this.fails = false});

  final bool fails;
  final _messages = StreamController<String>();
  var closed = false;

  @override
  Future<void> get ready => fails ? Future.error(StateError('refused')) : Future.value();

  @override
  Stream<String> get messages => _messages.stream;

  void send(String message) => _messages.add(message);

  void drop() => _messages.close();

  @override
  Future<void> close() async {
    closed = true;
    // Not awaited: closing a controller nobody listens to never completes.
    if (!_messages.isClosed) unawaited(_messages.close());
  }
}

/// Gives the stream the connections in order, and counts the tries.
class _Connector {
  _Connector(this.connections);

  final List<_FakeConnection> connections;
  var tries = 0;

  EventConnection call(Uri uri) => connections[tries++];
}

final _url = Uri.parse('ws://127.0.0.1:7878/api/v1/ws');

EventStream _streamOver(_Connector connector) {
  return EventStream(url: _url, connector: connector.call, delay: (_) async {});
}

const _hello = '{"type":"hello","version":"0.1.0"}';

void main() {
  test('events sent by the daemon are published in order', () async {
    final connection = _FakeConnection();
    final stream = _streamOver(_Connector([connection]));
    final received = <ServerEvent>[];
    stream.events.listen(received.add);

    stream.start();
    await pumpEventQueue();
    connection.send(_hello);
    connection.send('{"type":"library.updated"}');
    await pumpEventQueue();
    await stream.stop();

    expect(received, [isA<HelloEvent>(), isA<LibraryUpdatedEvent>()]);
  });

  test('a message that breaks the contract is skipped and the link stays up', () async {
    final connection = _FakeConnection();
    final stream = _streamOver(_Connector([connection]));
    final received = <ServerEvent>[];
    stream.events.listen(received.add);

    stream.start();
    await pumpEventQueue();
    connection.send('not json');
    connection.send('{"type":"hello"}');
    connection.send(_hello);
    await pumpEventQueue();
    final status = stream.currentStatus;
    await stream.stop();

    expect(received, [isA<HelloEvent>()]);
    expect(status, ConnectionStatus.connected);
  });

  test('the status goes from connecting to connected, then to disconnected on stop', () async {
    final stream = _streamOver(_Connector([_FakeConnection()]));
    final statuses = <ConnectionStatus>[];
    stream.status.listen(statuses.add);

    stream.start();
    await pumpEventQueue();
    await stream.stop();

    expect(statuses, [
      ConnectionStatus.connecting,
      ConnectionStatus.connected,
      ConnectionStatus.disconnected,
    ]);
  });

  test('it connects again after the link drops', () async {
    final first = _FakeConnection();
    final second = _FakeConnection();
    final connector = _Connector([first, second]);
    final stream = _streamOver(connector);
    final received = <ServerEvent>[];
    stream.events.listen(received.add);

    stream.start();
    await pumpEventQueue();
    first.send(_hello);
    first.drop();
    await pumpEventQueue();
    second.send('{"type":"library.updated"}');
    await pumpEventQueue();
    await stream.stop();

    expect(connector.tries, 2);
    expect(received, [isA<HelloEvent>(), isA<LibraryUpdatedEvent>()]);
  });

  test('it tries again when the daemon refuses the connection', () async {
    final connector = _Connector([_FakeConnection(fails: true), _FakeConnection(fails: true), _FakeConnection()]);
    final stream = _streamOver(connector);

    stream.start();
    await pumpEventQueue();
    final status = stream.currentStatus;
    await stream.stop();

    expect(connector.tries, 3);
    expect(status, ConnectionStatus.connected);
  });

  test('stop closes the connection and stops the tries', () async {
    final connection = _FakeConnection();
    final connector = _Connector([connection, _FakeConnection()]);
    final stream = _streamOver(connector);

    stream.start();
    await pumpEventQueue();
    await stream.stop();

    expect(connection.closed, isTrue);
    expect(connector.tries, 1);
  });

  test('the wait before a new try grows from 1 s to 30 s', () {
    expect(EventStream.backoff(1), const Duration(seconds: 2));
    expect(EventStream.backoff(2), const Duration(seconds: 4));
    expect(EventStream.backoff(4), const Duration(seconds: 16));
    expect(EventStream.backoff(10), const Duration(seconds: 30));
  });
}
