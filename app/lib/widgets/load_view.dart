import 'package:copycast_app/api/errors.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:copycast_app/widgets/cassette_loader.dart';
import 'package:copycast_app/widgets/no_signal.dart';
import 'package:copycast_app/widgets/tv_button.dart';
import 'package:material_ui/material_ui.dart';

/// Loads data from the daemon and shows the loading, error, empty or loaded
/// state, the same way on every screen.
///
/// On a full screen ([compact] false) the error state gives the focus to Try
/// again, so the remote is never left with nothing to focus. An unreachable
/// daemon shows the "No signal" screen.
/// A compact view is one part of a screen that has other buttons: it takes
/// no focus and shows no Back button.
class LoadView<T> extends StatefulWidget {
  const LoadView({
    super.key,
    required this.load,
    required this.builder,
    this.isEmpty,
    this.compact = false,
    this.emptyBuilder,
    this.errorBuilder,
  }) : assert(isEmpty == null || emptyBuilder != null, 'an empty state needs its own look');

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;

  /// Whether the loaded data has nothing to show. Null: never empty.
  final bool Function(T data)? isEmpty;
  final bool compact;

  /// The screen's look for the empty state, required with [isEmpty].
  final WidgetBuilder? emptyBuilder;

  /// A screen's own look for the error state, in place of the standard one.
  final Widget Function(BuildContext context, Object error, VoidCallback retry)? errorBuilder;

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
          return _Loading(label: strings.loading, caption: strings.rewinding);
        }
        if (snapshot.hasError) {
          final custom = widget.errorBuilder;
          if (custom != null) return custom(context, snapshot.error!, _retry);
          return _error(context, strings, snapshot.error!);
        }
        final data = snapshot.data as T;
        if (widget.isEmpty?.call(data) ?? false) return widget.emptyBuilder!(context);
        return widget.builder(context, data);
      },
    );
  }

  Widget _error(BuildContext context, AppLocalizations strings, Object error) {
    final compact = widget.compact;
    final actions = <Widget>[
      TvButton(label: strings.retry, autofocus: !compact, onActivate: _retry),
      if (!compact && Navigator.of(context).canPop())
        TvButton(label: strings.back, onActivate: () => Navigator.of(context).maybePop()),
    ];
    final text = describeLoadError(error, strings);
    if (!compact && error is ConnectionException) {
      return NoSignal(title: strings.noSignal, message: text, actions: actions);
    }
    return _Message(text: text, compact: compact, actions: actions);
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
  const _Loading({required this.label, required this.caption});

  final String label;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Semantics(
          liveRegion: true,
          label: label,
          child: ExcludeSemantics(child: CassetteLoader(caption: caption)),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.actions, required this.compact});

  final String text;
  final List<Widget> actions;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: compact ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Semantics(liveRegion: true, child: Text(text, style: Theme.of(context).textTheme.bodyLarge)),
        const SizedBox(height: 32),
        Wrap(spacing: 24, runSpacing: 24, children: actions),
      ],
    );
    if (compact) return Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: content);
    return Center(child: Padding(padding: const EdgeInsets.all(48), child: content));
  }
}
