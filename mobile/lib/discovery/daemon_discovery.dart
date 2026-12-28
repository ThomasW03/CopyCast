import 'package:copycast_remote/api/daemon_address.dart';

/// A daemon announced on the local network.
class DiscoveredDaemon {
  const DiscoveredDaemon({required this.name, required this.address, this.version});

  /// The mDNS instance name, `CopyCast` by default.
  final String name;
  final DaemonAddress address;

  /// From the `version` TXT record, when the daemon sent it.
  final String? version;
}

/// Finds the daemons that announce `_copycast._tcp` on the local network.
///
/// This is a seam: screens only need [search], so tests give them a fake.
abstract interface class DaemonDiscovery {
  /// The daemons found, one at a time, until [timeout] or until the listener
  /// cancels. A daemon may be reported more than once.
  Stream<DiscoveredDaemon> search({Duration timeout});
}

/// The mDNS service type of the daemon (`docs/technical/control-api.md`).
const copycastServiceType = '_copycast._tcp';
