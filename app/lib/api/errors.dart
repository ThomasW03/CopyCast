/// Everything that can go wrong when talking to the daemon.
///
/// Screens catch [DaemonException] and show a message; each subclass says
/// what happened.
sealed class DaemonException implements Exception {
  const DaemonException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The daemon answered with an error status (404, 422...).
final class ApiException extends DaemonException {
  const ApiException({
    required this.statusCode,
    required this.code,
    required String message,
  }) : super(message);

  /// HTTP status of the answer.
  final int statusCode;

  /// Machine-readable code from the contract's error body, or `unknown` when
  /// the daemon did not send one.
  final String code;

  @override
  String toString() => 'ApiException($statusCode $code): $message';
}

/// The daemon did not answer: it is stopped, unreachable or too slow.
final class ConnectionException extends DaemonException {
  const ConnectionException(super.message);
}

/// The daemon answered, but not with what the contract describes.
final class MalformedResponseException extends DaemonException {
  const MalformedResponseException(super.message);
}
