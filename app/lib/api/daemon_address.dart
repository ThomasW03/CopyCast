/// Where the daemon listens.
///
/// The default is the address the daemon uses when started without options.
class DaemonAddress {
  const DaemonAddress({this.host = '127.0.0.1', this.port = 7878});

  final String host;
  final int port;

  /// Base address of the HTTP routes.
  Uri get apiUri => Uri(scheme: 'http', host: host, port: port, path: '/api/v1');

  /// Address of the WebSocket that streams events.
  Uri get eventsUri => Uri(scheme: 'ws', host: host, port: port, path: '/api/v1/ws');

  @override
  bool operator ==(Object other) =>
      other is DaemonAddress && other.host == host && other.port == port;

  @override
  int get hashCode => Object.hash(host, port);

  @override
  String toString() => '$host:$port';
}
