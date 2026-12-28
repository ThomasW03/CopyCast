import 'package:copycast_remote/api/daemon_address.dart';

/// A daemon this phone is paired with: where it is, and the token it gave.
class SavedPairing {
  const SavedPairing({required this.address, required this.token});

  final DaemonAddress address;

  /// Sent as a bearer token with every request.
  final String token;
}
