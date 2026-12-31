import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The field where the user types the code shown on the living-room screen.
class CodeForm extends StatefulWidget {
  const CodeForm({super.key, required this.busy, required this.onSubmit});

  final bool busy;
  final ValueChanged<String> onSubmit;

  @override
  State<CodeForm> createState() => _CodeFormState();
}

class _CodeFormState extends State<CodeForm> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _code.text.trim();
    if (code.isNotEmpty && !widget.busy) widget.onSubmit(code);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _code,
          autofocus: true,
          decoration: InputDecoration(labelText: texts.codeLabel),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autofillHints: const [AutofillHints.oneTimeCode],
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(letterSpacing: 8),
          textAlign: TextAlign.center,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: widget.busy ? null : _submit, child: Text(texts.pair)),
      ],
    );
  }
}
