import 'package:material_ui/material_ui.dart';

/// Makes any widget reachable and usable from a remote.
///
/// Every screen builds its buttons, tiles and cards with this widget, so the
/// focus looks and behaves the same everywhere:
/// - a thick border, a shadow and a small zoom show the focus, whatever the input mode
///   (Flutter hides the focus after a mouse click; a television must not);
/// - Enter, Select, the gamepad A button, a click or a tap call [onActivate];
/// - the focused widget scrolls into view;
/// - [isFocused] tells the child, so it can change its own colours;
/// - screen readers announce [label] as a button.
class TvFocusable extends StatefulWidget {
  const TvFocusable({
    super.key,
    required this.label,
    required this.onActivate,
    required this.child,
    this.autofocus = false,
    this.focusNode,
  });

  /// What a screen reader says, for example "Movies".
  final String label;

  final VoidCallback onActivate;
  final Widget child;

  /// Give the focus to this widget when its screen opens. Each screen sets it
  /// on exactly one widget, so the focus is never lost on a screen change.
  final bool autofocus;

  final FocusNode? focusNode;

  /// Thickness of the focus border.
  static const borderWidth = 6.0;

  /// Whether the [TvFocusable] around [context] has the focus.
  static bool isFocused(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_Focused>()?.focused ?? false;
  }

  @override
  State<TvFocusable> createState() => _TvFocusableState();
}

class _TvFocusableState extends State<TvFocusable> {
  var _focused = false;

  void _onFocusChange(bool focused) {
    setState(() => _focused = focused);
    if (focused) _scrollIntoView();
  }

  /// Waits for the end of the frame: the focus can arrive before the first
  /// layout, when there is no size to scroll to yet.
  void _scrollIntoView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: _animationDuration(context),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final duration = _animationDuration(context);
    return FocusableActionDetector(
      autofocus: widget.autofocus,
      focusNode: widget.focusNode,
      onFocusChange: _onFocusChange,
      mouseCursor: SystemMouseCursors.click,
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
          widget.onActivate();
          return null;
        }),
      },
      child: Semantics(
        button: true,
        label: widget.label,
        excludeSemantics: true,
        onTap: widget.onActivate,
        child: GestureDetector(
          onTap: widget.onActivate,
          child: AnimatedScale(
            scale: _focused ? 1.05 : 1.0,
            duration: duration,
            child: AnimatedContainer(
              duration: duration,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _focused ? theme.focusColor : Colors.transparent,
                  width: TvFocusable.borderWidth,
                ),
                // Outside only: a card with a transparent background must not darken.
                boxShadow: [
                  if (_focused)
                    const BoxShadow(
                      color: Color(0x8C000000),
                      blurRadius: 36,
                      blurStyle: BlurStyle.outer,
                    ),
                ],
              ),
              child: _Focused(focused: _focused, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

class _Focused extends InheritedWidget {
  const _Focused({required this.focused, required super.child});

  final bool focused;

  @override
  bool updateShouldNotify(_Focused old) => old.focused != focused;
}

/// No animation when the system asks to reduce motion.
Duration _animationDuration(BuildContext context) {
  final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return reduceMotion ? Duration.zero : const Duration(milliseconds: 120);
}
