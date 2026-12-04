import 'package:copycast_app/api/daemon_client.dart';
import 'package:material_ui/material_ui.dart';

/// Gives every screen the client of the daemon.
class DaemonScope extends InheritedWidget {
  const DaemonScope({super.key, required this.client, required super.child});

  final DaemonClient client;

  /// The client of the nearest scope. It never changes while the app runs,
  /// so reading it creates no dependency: this works in `initState` too.
  static DaemonClient of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<DaemonScope>();
    assert(scope != null, 'No DaemonScope above this widget');
    return scope!.client;
  }

  @override
  bool updateShouldNotify(DaemonScope oldWidget) => client != oldWidget.client;
}
