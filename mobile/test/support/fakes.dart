import 'dart:async';

import 'package:copycast_remote/discovery/daemon_discovery.dart';
import 'package:copycast_remote/pairing/pairing_store.dart';
import 'package:copycast_remote/pairing/saved_pairing.dart';

/// Keeps the pairing in memory.
class MemoryPairingStore implements PairingStore {
  MemoryPairingStore([this.saved]);

  SavedPairing? saved;

  @override
  Future<SavedPairing?> load() async => saved;

  @override
  Future<void> save(SavedPairing pairing) async => saved = pairing;

  @override
  Future<void> clear() async => saved = null;
}

/// Finds [daemons] at once, then ends the search.
class FakeDiscovery implements DaemonDiscovery {
  FakeDiscovery([this.daemons = const []]);

  List<DiscoveredDaemon> daemons;
  var searches = 0;

  @override
  Stream<DiscoveredDaemon> search({Duration timeout = const Duration(seconds: 5)}) {
    searches++;
    return Stream.fromIterable(daemons);
  }
}
