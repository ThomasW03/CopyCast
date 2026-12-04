import 'package:copycast_app/api/errors.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:copycast_app/widgets/tv_button.dart';
import 'package:material_ui/material_ui.dart';

/// Loads data from the daemon and shows the loading, error, empty or loaded
/// state, the same way on every screen.
///
/// On a full screen ([compact] false) the error and empty states give the
/// focus to a button, so the remote is never left with nothing to focus:
/// Try again on an error, Back when there is nothing to show.
/// A compact view is one part of a screen that has other buttons: it takes
/// no focus and shows no Back button.
class LoadView<T> extends StatefulWidget {
  const LoadView({
    super.key,
    required this.load,
    required this.builder,
    this.isEmpty,
    this.emptyMessage,
    this.compact = false,
  });

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;

  /// Whether the loaded data has nothing to show. Null: never empty.
  final bool Function(T data)? isEmpty;
  final String? emptyMessage;
  final bool compact;

  @override
  State<LoadView<T>> createState() => _LoadViewState<T>();
}

class _LoadViewState<T> extends State<LoadView<T>> {
  late Future<T> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  void _retry() {
    setState(() {
      _future = widget.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _Loading(label: strings.loading);
        }
        if (snapshot.hasError) {
          return _Message(
            icon: Icons.error_outline,
            text: describeLoadError(snapshot.error!, strings),
            compact: widget.compact,
            actions: [
              TvButton(label: strings.retry, icon: Icons.refresh, autofocus: !widget.compact, onActivate: _retry),
              if (!widget.compact && Navigator.of(context).canPop()) _backButton(context, strings, autofocus: false),
            ],
          );
        }
        final data = snapshot.data as T;
        if (widget.isEmpty?.call(data) ?? false) {
          return _Message(
            icon: Icons.inbox_outlined,
            text: widget.emptyMessage ?? '',
            compact: widget.compact,
            actions: [
              if (!widget.compact && Navigator.of(context).canPop()) _backButton(context, strings, autofocus: true),
            ],
          );
        }
        return widget.builder(context, data);
      },
    );
  }

  Widget _backButton(BuildContext context, AppLocalizations strings, {required bool autofocus}) {
    return TvButton(
      label: strings.back,
      icon: Icons.arrow_back,
      autofocus: autofocus,
      onActivate: () => Navigator.of(context).maybePop(),
    );
  }
}

/// The sentence shown when the daemon could not give the data.
String describeLoadError(Object error, AppLocalizations strings) {
  return switch (error) {
    ConnectionException() => strings.errorUnreachable,
    ApiException(:final code) => strings.errorWithCode(code),
    MalformedResponseException() => strings.errorWithCode('malformed'),
    _ => strings.errorWithCode('unknown'),
  };
}

class _Loading extends StatelessWidget {
  const _Loading({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Semantics(
          liveRegion: true,
          label: label,
          child: const ExcludeSemantics(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, required this.actions, required this.compact});

  final IconData icon;
  final String text;
  final List<Widget> actions;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: compact ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: Icon(icon, size: 40)),
            const SizedBox(width: 16),
            Flexible(child: Semantics(liveRegion: true, child: Text(text, style: theme.textTheme.bodyLarge))),
          ],
        ),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 32),
          Wrap(spacing: 24, runSpacing: 24, children: actions),
        ],
      ],
    );
    if (compact) return Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: content);
    return Center(child: Padding(padding: const EdgeInsets.all(48), child: content));
  }
}
