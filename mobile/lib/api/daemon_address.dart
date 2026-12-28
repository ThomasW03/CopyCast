/// Where the daemon listens.
///
/// On a phone the host is the computer running the daemon, found on the
/// network or typed by the user. The daemon must listen on `--host 0.0.0.0`.
class DaemonAddress {
  const DaemonAddress({required this.host, this.port = defaultPort});

  /// The port the daemon uses when started without `--port`.
  static const defaultPort = 7878;

  final String host;
  final int port;

  /// Base address of the HTTP routes.
  Uri get apiUri => Uri(scheme: 'http', host: host, port: port, path: '/api/v1');

  /// Address of the WebSocket that streams events.
  Uri get eventsUri => Uri(scheme: 'ws', host: host, port: port, path: '/api/v1/ws');

  @override
  bool operator ==(Object other) => other is DaemonAddress && other.host == host && other.port == port;

  @override
  int get hashCode => Object.hash(host, port);

  @override
  String toString() => '$host:$port';
}
