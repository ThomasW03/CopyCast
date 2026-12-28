import 'package:copycast_remote/api/daemon_address.dart';
import 'package:copycast_remote/pairing/saved_pairing.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the pairing between two launches of the app.
abstract interface class PairingStore {
  /// The saved pairing, or null when the phone is not paired.
  Future<SavedPairing?> load();

  Future<void> save(SavedPairing pairing);

  /// Forgets the daemon: the next launch asks to pair again.
  Future<void> clear();
}

/// Keeps the pairing in the Android Keystore or the iOS Keychain, since the
/// token gives control of the media center.
final class SecurePairingStore implements PairingStore {
  SecurePairingStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _hostKey = 'daemon_host';
  static const _portKey = 'daemon_port';
  static const _tokenKey = 'daemon_token';

  @override
  Future<SavedPairing?> load() async {
    final host = await _storage.read(key: _hostKey);
    final port = int.tryParse(await _storage.read(key: _portKey) ?? '');
    final token = await _storage.read(key: _tokenKey);
    if (host == null || port == null || token == null) return null;
    return SavedPairing(
      address: DaemonAddress(host: host, port: port),
      token: token,
    );
  }

  @override
  Future<void> save(SavedPairing pairing) async {
    await _storage.write(key: _hostKey, value: pairing.address.host);
    await _storage.write(key: _portKey, value: '${pairing.address.port}');
    await _storage.write(key: _tokenKey, value: pairing.token);
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _hostKey);
    await _storage.delete(key: _portKey);
    await _storage.delete(key: _tokenKey);
  }
}
