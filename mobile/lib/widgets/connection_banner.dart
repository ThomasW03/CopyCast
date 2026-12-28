import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// A strip that says the live link with the daemon is down. Hidden when
/// connected.
class ConnectionBanner extends StatelessWidget {
  const ConnectionBanner({super.key, required this.status});

  final ConnectionStatus status;

  @override
  Widget build(BuildContext context) {
    if (status == ConnectionStatus.connected) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final texts = AppLocalizations.of(context)!;
    return Semantics(
      liveRegion: true,
      child: Material(
        color: colors.errorContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(Icons.sync_problem, color: colors.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(texts.reconnecting, style: TextStyle(color: colors.onErrorContainer)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
