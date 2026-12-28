import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/discovery/daemon_discovery.dart';
import 'package:copycast_remote/pairing/pairing_store.dart';
import 'package:material_ui/material_ui.dart';

/// Makes a client of the daemon at [address], with the token once paired.
typedef ClientFactory = DaemonClient Function(DaemonAddress address, {String? token});

/// Makes the event stream of the daemon at [address].
typedef EventStreamFactory = EventStream Function(DaemonAddress address);

/// Gives every screen what talks to the outside: the daemon, the network and
/// the storage. Tests put fakes here.
class RemoteDependencies extends InheritedWidget {
  const RemoteDependencies({
    super.key,
    required this.store,
    required this.discovery,
    required this.clientFactory,
    required this.eventStreamFactory,
    required super.child,
  });

  final PairingStore store;
  final DaemonDiscovery discovery;
  final ClientFactory clientFactory;
  final EventStreamFactory eventStreamFactory;

  /// The dependencies never change while the app runs, so reading them
  /// creates no dependency: this works in `initState` too.
  static RemoteDependencies of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<RemoteDependencies>();
    assert(scope != null, 'No RemoteDependencies above this widget');
    return scope!;
  }

  @override
  bool updateShouldNotify(RemoteDependencies oldWidget) => false;
}
