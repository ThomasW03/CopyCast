import 'dart:async';

import 'package:copycast_remote/features/connect/connect_page.dart';
import 'package:copycast_remote/features/library/library_page.dart';
import 'package:copycast_remote/features/remote/remote_page.dart';
import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:copycast_remote/pairing/saved_pairing.dart';
import 'package:copycast_remote/remote_dependencies.dart';
import 'package:copycast_remote/session/remote_session.dart';
import 'package:copycast_remote/widgets/connection_banner.dart';
import 'package:material_ui/material_ui.dart';

/// The app once paired: the remote and the library, in two tabs.
class RemoteHome extends StatefulWidget {
  const RemoteHome({super.key, required this.pairing});

  final SavedPairing pairing;

  @override
  State<RemoteHome> createState() => _RemoteHomeState();
}

class _RemoteHomeState extends State<RemoteHome> {
  late final RemoteSession _session;
  var _tab = 0;

  @override
  void initState() {
    super.initState();
    final dependencies = RemoteDependencies.of(context);
    final address = widget.pairing.address;
    _session = RemoteSession(
      client: dependencies.clientFactory(address, token: widget.pairing.token),
      events: dependencies.eventStreamFactory(address),
    );
    unawaited(_session.start());
  }

  @override
  void dispose() {
    _session.dispose();
    _session.client.close();
    super.dispose();
  }

  Future<void> _forget() async {
    final texts = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(texts.forgetTitle),
        content: Text(texts.forgetBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(texts.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(texts.forget)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await RemoteDependencies.of(context).store.clear();
    if (!mounted) return;
    await Navigator.of(context)
        .pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => const ConnectPage()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? texts.remoteTitle : texts.libraryTitle),
        actions: [IconButton(icon: const Icon(Icons.link_off), tooltip: texts.forgetTitle, onPressed: _forget)],
      ),
      body: ListenableBuilder(
        listenable: _session,
        builder: (context, _) => Column(
          children: [
            ConnectionBanner(status: _session.connection),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [
                  RemotePage(session: _session),
                  LibraryPage(session: _session, onPlayed: () => setState(() => _tab = 0)),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (tab) => setState(() => _tab = tab),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.settings_remote_outlined),
            selectedIcon: const Icon(Icons.settings_remote),
            label: texts.remoteTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.video_library_outlined),
            selectedIcon: const Icon(Icons.video_library),
            label: texts.libraryTitle,
          ),
        ],
      ),
    );
  }
}
