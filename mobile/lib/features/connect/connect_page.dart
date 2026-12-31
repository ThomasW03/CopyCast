import 'dart:async';

import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/discovery/daemon_discovery.dart';
import 'package:copycast_remote/features/connect/manual_address_form.dart';
import 'package:copycast_remote/features/pairing/pair_page.dart';
import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:copycast_remote/remote_dependencies.dart';
import 'package:copycast_remote/widgets/error_text.dart';
import 'package:material_ui/material_ui.dart';

/// First screen of an unpaired phone: find the media center on the network,
/// or type its address, then go on to pairing.
class ConnectPage extends StatefulWidget {
  const ConnectPage({super.key});

  @override
  State<ConnectPage> createState() => _ConnectPageState();
}

class _ConnectPageState extends State<ConnectPage> {
  final _found = <DaemonAddress, DiscoveredDaemon>{};
  StreamSubscription<DiscoveredDaemon>? _search;
  var _searching = false;
  DaemonAddress? _checking;
  DaemonException? _error;

  @override
  void initState() {
    super.initState();
    _startSearch();
  }

  @override
  void dispose() {
    unawaited(_search?.cancel());
    super.dispose();
  }

  void _startSearch() {
    unawaited(_search?.cancel());
    setState(() {
      _found.clear();
      _searching = true;
    });
    final discovery = RemoteDependencies.of(context).discovery;
    _search = discovery.search().listen(
      (daemon) => setState(() => _found[daemon.address] = daemon),
      onError: (Object _) => setState(() => _searching = false),
      onDone: () => setState(() => _searching = false),
    );
  }

  /// Checks that a CopyCast daemon answers at [address], then opens pairing.
  Future<void> _choose(DaemonAddress address) async {
    setState(() {
      _checking = address;
      _error = null;
    });
    final client = RemoteDependencies.of(context).clientFactory(address);
    try {
      await client.health();
    } on DaemonException catch (error) {
      if (mounted) setState(() => _error = error);
      return;
    } finally {
      client.close();
      if (mounted) setState(() => _checking = null);
    }
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PairPage(address: address)));
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(texts.connectTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(texts.connectIntro, style: theme.textTheme.bodyLarge),
          ),
          _header(texts.foundOnNetwork),
          if (_searching) ListTile(leading: const _SmallSpinner(), title: Text(texts.searching)),
          if (!_searching && _found.isEmpty) ListTile(title: Text(texts.nothingFound)),
          for (final daemon in _found.values) _daemonTile(texts, daemon),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TextButton.icon(
                onPressed: _searching ? null : _startSearch,
                icon: const Icon(Icons.refresh),
                label: Text(texts.searchAgain),
              ),
            ),
          ),
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Semantics(
                liveRegion: true,
                child: Text(describeError(texts, error), style: TextStyle(color: theme.colorScheme.error)),
              ),
            ),
          const Divider(height: 32),
          _header(texts.enterAddress),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ManualAddressForm(busy: _checking != null, onSubmit: _choose),
          ),
        ],
      ),
    );
  }

  Widget _header(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Semantics(header: true, child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
    );
  }

  Widget _daemonTile(AppLocalizations texts, DiscoveredDaemon daemon) {
    final checking = _checking == daemon.address;
    return ListTile(
      leading: const Icon(Icons.tv),
      title: Text(daemon.name),
      subtitle: Text('${daemon.address}'),
      trailing: checking ? const _SmallSpinner() : const Icon(Icons.chevron_right),
      enabled: _checking == null,
      onTap: () => _choose(daemon.address),
    );
  }
}

class _SmallSpinner extends StatelessWidget {
  const _SmallSpinner();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 3));
  }
}
