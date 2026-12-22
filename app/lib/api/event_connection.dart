import 'package:web_socket_channel/web_socket_channel.dart';

/// One WebSocket connection to the daemon.
///
/// This is a seam: [EventStream] only needs these three things, so tests give
/// it a fake connection instead of opening a real socket.
abstract interface class EventConnection {
  /// Completes when the connection is open, or fails when it cannot be.
  Future<void> get ready;

  /// The text messages received. The stream ends when the connection closes.
  Stream<String> get messages;

  Future<void> close();
}

/// Opens a connection to [uri].
typedef EventConnector = EventConnection Function(Uri uri);

/// The real connection, over `web_socket_channel`.
final class WebSocketEventConnection implements EventConnection {
  WebSocketEventConnection(Uri uri) : _channel = WebSocketChannel.connect(uri);

  final WebSocketChannel _channel;

  @override
  Future<void> get ready => _channel.ready;

  @override
  Stream<String> get messages => _channel.stream.where((message) => message is String).cast<String>();

  @override
  Future<void> close() => _channel.sink.close();
}
