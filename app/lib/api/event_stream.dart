import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:copycast_app/api/event_connection.dart';
import 'package:copycast_app/api/json_fields.dart';
import 'package:copycast_app/api/models/server_event.dart';

/// State of the link with the daemon, for a "reconnecting..." banner.
enum ConnectionStatus { connecting, connected, disconnected }

/// Streams the daemon's events and reconnects by itself when the link drops.
///
/// Call [start] once. [events] and [status] are broadcast streams: listen to
/// them before [start] to miss nothing. Call [stop] when the app is done.
class EventStream {
  EventStream({
    required this.url,
    EventConnector? connector,
    Future<void> Function(Duration)? delay,
  })  : _connector = connector ?? WebSocketEventConnection.new,
        _delay = delay ?? Future<void>.delayed;

  final Uri url;
  final EventConnector _connector;
  final Future<void> Function(Duration) _delay;

  final _events = StreamController<ServerEvent>.broadcast();
  final _status = StreamController<ConnectionStatus>.broadcast();

  /// Completes on [stop], so a wait before a new try ends at once.
  final _stopSignal = Completer<void>();

  EventConnection? _connection;
  Future<void>? _running;
  var _stopped = false;
  var _current = ConnectionStatus.disconnected;

  Stream<ServerEvent> get events => _events.stream;

  Stream<ConnectionStatus> get status => _status.stream;

  ConnectionStatus get currentStatus => _current;

  /// Starts connecting. Does nothing when already started.
  void start() {
    _running ??= _keepConnected();
  }

  /// Closes the connection and stops reconnecting.
  Future<void> stop() async {
    _stopped = true;
    if (!_stopSignal.isCompleted) _stopSignal.complete();
    await _connection?.close();
    await _running;
    await _events.close();
    await _status.close();
  }

  /// How long to wait before the next try: 1 s, 2 s, 4 s... up to 30 s.
  static Duration backoff(int failures) {
    return Duration(seconds: min(pow(2, failures).toInt(), 30));
  }

  Future<void> _keepConnected() async {
    var failures = 0;
    while (!_stopped) {
      _setStatus(ConnectionStatus.connecting);
      final wasConnected = await _listenOnce();
      failures = wasConnected ? 0 : failures + 1;
      if (_stopped) break;
      _setStatus(ConnectionStatus.disconnected);
      await Future.any([_delay(backoff(failures)), _stopSignal.future]);
    }
    _setStatus(ConnectionStatus.disconnected);
  }

  /// Listens until the connection closes. Returns whether it ever opened.
  Future<bool> _listenOnce() async {
    final connection = _connector(url);
    _connection = connection;
    var opened = false;
    try {
      await connection.ready;
      opened = true;
      _setStatus(ConnectionStatus.connected);
      await for (final message in connection.messages) {
        _publish(message);
      }
    } on Object {
      // A failed or dropped connection is not an error for the caller: the
      // loop above tries again.
    } finally {
      _connection = null;
      await _closeQuietly(connection);
    }
    return opened;
  }

  void _publish(String message) {
    try {
      _events.add(ServerEvent.fromJson(asObject(jsonDecode(message))));
    } on FormatException {
      // A message that does not match the contract is skipped, so one bad
      // message does not cut the link.
    }
  }

  void _setStatus(ConnectionStatus status) {
    if (_current == status || _status.isClosed) return;
    _current = status;
    _status.add(status);
  }

  Future<void> _closeQuietly(EventConnection connection) async {
    try {
      await connection.close();
    } on Object {
      // Already closed.
    }
  }
}
