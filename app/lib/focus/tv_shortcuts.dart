import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Asks to leave the current screen or close the current dialog.
class GoBackIntent extends Intent {
  const GoBackIntent();
}

/// Keys of a remote, a keyboard and a gamepad, added to Flutter's defaults.
///
/// Flutter already moves the focus with the arrow keys and activates with
/// Enter and Space. This adds the other keys a remote or a gamepad sends,
/// and one meaning for "back" whatever the device.
///
/// Gamepad keys only arrive when the platform turns the gamepad into key
/// events (Linux and Android do; Windows needs a plugin, see issue #32).
const Map<ShortcutActivator, Intent> tvShortcuts = <ShortcutActivator, Intent>{
  SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
  SingleActivator(LogicalKeyboardKey.select): ActivateIntent(),
  SingleActivator(LogicalKeyboardKey.gameButtonA): ActivateIntent(),
  SingleActivator(LogicalKeyboardKey.escape): GoBackIntent(),
  SingleActivator(LogicalKeyboardKey.backspace): GoBackIntent(),
  SingleActivator(LogicalKeyboardKey.goBack): GoBackIntent(),
  SingleActivator(LogicalKeyboardKey.browserBack): GoBackIntent(),
  SingleActivator(LogicalKeyboardKey.gameButtonB): GoBackIntent(),
};

/// Closes the screen or dialog that holds the focus.
///
/// It pops the navigator of the focused widget, so a dialog closes before the
/// screen behind it, and the first screen is never closed.
class GoBackAction extends ContextAction<GoBackIntent> {
  @override
  Object? invoke(GoBackIntent intent, [BuildContext? context]) {
    if (context == null) return null;
    Navigator.maybeOf(context)?.maybePop();
    return null;
  }
}

/// Actions to give to the app with [tvShortcuts].
Map<Type, Action<Intent>> tvActions() => <Type, Action<Intent>>{GoBackIntent: GoBackAction()};
