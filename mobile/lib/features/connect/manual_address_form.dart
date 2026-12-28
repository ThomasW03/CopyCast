import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Two fields to type where the daemon listens, when the network search
/// finds nothing.
class ManualAddressForm extends StatefulWidget {
  const ManualAddressForm({super.key, required this.busy, required this.onSubmit});

  /// Disables the button while an address is being checked.
  final bool busy;
  final ValueChanged<DaemonAddress> onSubmit;

  @override
  State<ManualAddressForm> createState() => _ManualAddressFormState();
}

class _ManualAddressFormState extends State<ManualAddressForm> {
  final _form = GlobalKey<FormState>();
  final _host = TextEditingController();
  final _port = TextEditingController(text: '${DaemonAddress.defaultPort}');

  @override
  void dispose() {
    _host.dispose();
    _port.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    widget.onSubmit(DaemonAddress(host: _host.text.trim(), port: int.parse(_port.text)));
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context)!;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _host,
            decoration: InputDecoration(labelText: texts.hostLabel, hintText: '192.168.1.20'),
            keyboardType: TextInputType.url,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            validator: (value) => _validHost(value) ? null : texts.hostInvalid,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _port,
            decoration: InputDecoration(labelText: texts.portLabel),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            validator: (value) => _validPort(value) ? null : texts.portInvalid,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: widget.busy ? null : _submit, child: Text(texts.connect)),
        ],
      ),
    );
  }

  static bool _validHost(String? value) {
    final host = value?.trim() ?? '';
    if (host.isEmpty || host.contains(RegExp(r'[\s/:]'))) return false;
    return Uri.tryParse('http://$host') != null;
  }

  static bool _validPort(String? value) {
    final port = int.tryParse(value ?? '');
    return port != null && port > 0 && port < 65536;
  }
}
