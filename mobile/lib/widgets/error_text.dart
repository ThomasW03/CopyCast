import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The message shown to the user for [error].
String describeError(AppLocalizations texts, DaemonException error) {
  return switch (error) {
    ConnectionException() => texts.errorUnreachable,
    ApiException(:final code) => texts.errorWithCode(code),
    MalformedResponseException() => texts.errorMalformed,
  };
}

/// An error with a button to try again, centred in the space left.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final DaemonException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off, size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text(describeError(texts, error), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onRetry, child: Text(texts.retry)),
          ],
        ),
      ),
    );
  }
}
