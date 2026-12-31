import 'dart:async';

import 'package:bonsoir/bonsoir.dart';
import 'package:copycast_remote/api/daemon_address.dart';
import 'package:copycast_remote/discovery/daemon_discovery.dart';

/// Finds the daemons with the phone's own mDNS service: NSD on Android,
/// Bonjour on iOS. Neither needs a multicast entitlement.
final class MdnsDiscovery implements DaemonDiscovery {
  @override
  Stream<DiscoveredDaemon> search({Duration timeout = const Duration(seconds: 5)}) {
    late final StreamController<DiscoveredDaemon> found;
    BonsoirDiscovery? discovery;
    StreamSubscription<BonsoirDiscoveryEvent>? events;
    Timer? timer;

    var finished = false;

    // Runs once: at the timeout, then again when the stream is cancelled or
    // closed. bonsoir throws when a discovery is stopped twice.
    Future<void> finish() async {
      if (finished) return;
      finished = true;
      timer?.cancel();
      await events?.cancel();
      try {
        await discovery?.stop();
      } on Object {
        // Already stopped by the platform: nothing left to release.
      }
      if (!found.isClosed) await found.close();
    }

    Future<void> begin() async {
      try {
        final bonsoir = BonsoirDiscovery(type: copycastServiceType);
        discovery = bonsoir;
        await bonsoir.initialize();
        events = bonsoir.eventStream?.listen((event) => _onEvent(bonsoir, event, found));
        await bonsoir.start();
        timer = Timer(timeout, finish);
      } on Object catch (error, stack) {
        if (!found.isClosed) found.addError(error, stack);
        await finish();
      }
    }

    found = StreamController<DiscoveredDaemon>(onListen: begin, onCancel: finish);
    return found.stream;
  }

  void _onEvent(BonsoirDiscovery discovery, BonsoirDiscoveryEvent event, StreamController<DiscoveredDaemon> found) {
    switch (event) {
      case BonsoirDiscoveryServiceFoundEvent(:final service):
        unawaited(service.resolve(discovery.serviceResolver));
      case BonsoirDiscoveryServiceResolvedEvent(:final service) || BonsoirDiscoveryServiceUpdatedEvent(:final service):
        final daemon = toDaemon(service);
        if (daemon != null && !found.isClosed) found.add(daemon);
      default:
        break;
    }
  }

  /// Reads a resolved service. Null while it has no address yet.
  static DiscoveredDaemon? toDaemon(BonsoirService service) {
    final host = pickHost(service.hostAddresses);
    if (host == null) return null;
    return DiscoveredDaemon(
      name: service.name,
      address: DaemonAddress(host: host, port: service.port),
      version: service.attributes['version'],
    );
  }

  /// Prefers an IPv4 address: an IPv6 link-local one (`fe80::...`) cannot be
  /// used in a URL without its zone.
  static String? pickHost(List<String> addresses) {
    for (final address in addresses) {
      if (!address.contains(':')) return address;
    }
    for (final address in addresses) {
      if (!address.toLowerCase().startsWith('fe80')) return address;
    }
    return null;
  }
}
