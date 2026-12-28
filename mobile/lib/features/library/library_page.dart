import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/features/library/kind_filter.dart';
import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:copycast_remote/session/remote_session.dart';
import 'package:copycast_remote/widgets/duration_format.dart';
import 'package:copycast_remote/widgets/error_text.dart';
import 'package:copycast_remote/widgets/media_kind_label.dart';
import 'package:material_ui/material_ui.dart';

/// The media of the library. A tap plays one on the big screen.
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.session, required this.onPlayed});

  final RemoteSession session;

  /// Called once a media is sent to the big screen, to show the remote.
  final VoidCallback onPlayed;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  MediaKind? _kind;

  Future<void> _play(MediaItem item) async {
    await widget.session.play(item);
    if (mounted && widget.session.commandError == null) widget.onPlayed();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context)!;
    final session = widget.session;
    final library = session.library;
    final error = session.libraryError;
    if (error != null) return ErrorView(error: error, onRetry: session.loadLibrary);
    if (library == null) return Center(child: CircularProgressIndicator(semanticsLabel: texts.loading));
    final shown = [
      for (final item in library)
        if (_kind == null || item.kind == _kind) item,
    ];
    return RefreshIndicator(
      onRefresh: session.loadLibrary,
      child: ListView(
        children: [
          KindFilter(selected: _kind, onSelected: (kind) => setState(() => _kind = kind)),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(texts.emptyLibrary, textAlign: TextAlign.center),
            ),
          for (final item in shown)
            ListTile(
              leading: Icon(mediaKindIcon(item.kind)),
              title: Text(item.title),
              subtitle: Text(mediaSubtitle(texts, item)),
              trailing: Text(formatClock(item.duration)),
              onTap: () => _play(item),
            ),
        ],
      ),
    );
  }
}
