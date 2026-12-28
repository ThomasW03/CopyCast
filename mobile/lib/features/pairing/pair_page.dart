import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/features/home/remote_home.dart';
import 'package:copycast_remote/features/pairing/code_form.dart';
import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:copycast_remote/pairing/saved_pairing.dart';
import 'package:copycast_remote/remote_dependencies.dart';
import 'package:copycast_remote/widgets/error_text.dart';
import 'package:material_ui/material_ui.dart';

/// Pairs the phone with the daemon at [address].
///
/// The phone sends its name, the living-room screen shows a code, and the
/// user types that code here. The token received is saved, then the remote
/// opens. See "Pairing" in `docs/technical/control-api.md`.
class PairPage extends StatefulWidget {
  const PairPage({super.key, required this.address});

  final DaemonAddress address;

  @override
  State<PairPage> createState() => _PairPageState();
}

class _PairPageState extends State<PairPage> {
  late final DaemonClient _client;
  final _name = TextEditingController();
  PairingRequest? _request;
  var _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _client = RemoteDependencies.of(context).clientFactory(widget.address);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_name.text.isEmpty) _name.text = AppLocalizations.of(context)!.defaultDeviceName;
  }

  @override
  void dispose() {
    _client.close();
    _name.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    await _run(() async {
      final request = await _client.createPairingRequest(name);
      setState(() => _request = request);
    });
  }

  Future<void> _confirm(String code) async {
    final request = _request!;
    final dependencies = RemoteDependencies.of(context);
    await _run(() async {
      final token = await _client.confirmPairingRequest(request.requestId, code);
      final pairing = SavedPairing(address: widget.address, token: token.token);
      await dependencies.store.save(pairing);
      if (!mounted) return;
      await Navigator.of(context)
          .pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => RemoteHome(pairing: pairing)), (_) => false);
    });
  }

  /// Runs one call to the daemon with a spinner, and shows why it failed.
  Future<void> _run(Future<void> Function() call) async {
    final texts = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await call();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.statusCode == 403 ? texts.wrongCode : describeError(texts, error));
    } on DaemonException catch (error) {
      if (mounted) setState(() => _error = describeError(texts, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final request = _request;
    return Scaffold(
      appBar: AppBar(title: Text(texts.pairTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(texts.pairingWith('${widget.address}'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          if (request == null) ..._nameStep(texts) else ..._codeStep(texts, request),
          if (_error case final error?) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(error, style: TextStyle(color: theme.colorScheme.error)),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _nameStep(AppLocalizations texts) {
    return [
      Text(texts.nameStepIntro, style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 16),
      TextField(
        controller: _name,
        decoration: InputDecoration(labelText: texts.deviceNameLabel),
        textInputAction: TextInputAction.send,
        onSubmitted: (_) => _ask(),
      ),
      const SizedBox(height: 16),
      FilledButton(onPressed: _busy ? null : _ask, child: Text(texts.askToPair)),
    ];
  }

  List<Widget> _codeStep(AppLocalizations texts, PairingRequest request) {
    final minutes = (request.expiresInSeconds / 60).ceil();
    return [
      Text(texts.codeStepIntro, style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 4),
      Text(texts.codeExpires(minutes), style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 16),
      CodeForm(busy: _busy, onSubmit: _confirm),
      const SizedBox(height: 8),
      TextButton(onPressed: _busy ? null : () => setState(() => _request = null), child: Text(texts.startOver)),
    ];
  }
}
