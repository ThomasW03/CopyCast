import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:copycast_remote/widgets/media_kind_label.dart';
import 'package:material_ui/material_ui.dart';

/// The title of the media on the big screen, or "Nothing is playing".
class NowPlaying extends StatelessWidget {
  const NowPlaying({super.key, required this.state, required this.item});

  final PlaybackState state;

  /// Null when stopped, or while the title is read.
  final MediaItem? item;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final item = this.item;
    final stopped = state.status == PlaybackStatus.stopped;
    final title = stopped ? texts.nothingPlaying : (item?.title ?? texts.unknownMedia);
    return Column(
      children: [
        Container(
          width: 160,
          height: 160,
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Icon(
            stopped || item == null ? Icons.tv : mediaKindIcon(item.kind),
            size: 72,
            color: theme.colorScheme.onSecondaryContainer,
          ),
        ),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
        ),
        const SizedBox(height: 4),
        Text(
          _statusLine(texts, item, stopped),
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  String _statusLine(AppLocalizations texts, MediaItem? item, bool stopped) {
    if (stopped) return texts.stoppedHint;
    final status = state.status == PlaybackStatus.playing ? texts.statusPlaying : texts.statusPaused;
    return item == null ? status : '$status · ${mediaSubtitle(texts, item)}';
  }
}
