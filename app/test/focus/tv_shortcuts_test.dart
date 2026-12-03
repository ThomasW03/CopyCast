import 'package:copycast_app/focus/tv_shortcuts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The intent [tvShortcuts] gives to [key], or null. `SingleActivator` has no
/// `==`, so the map is searched by the key of each activator.
Intent? _intentOf(LogicalKeyboardKey key) {
  for (final entry in tvShortcuts.entries) {
    final activator = entry.key;
    if (activator is SingleActivator && activator.trigger == key) return entry.value;
  }
  return null;
}

void main() {
  test('every Back key of a keyboard, a remote or a gamepad means go back', () {
    for (final key in [
      LogicalKeyboardKey.escape,
      LogicalKeyboardKey.backspace,
      LogicalKeyboardKey.goBack,
      LogicalKeyboardKey.browserBack,
      LogicalKeyboardKey.gameButtonB,
    ]) {
      expect(_intentOf(key), isA<GoBackIntent>(), reason: key.debugName);
    }
  });

  test('the OK keys of a remote, a numpad or a gamepad activate', () {
    for (final key in [
      LogicalKeyboardKey.numpadEnter,
      LogicalKeyboardKey.select,
      LogicalKeyboardKey.gameButtonA,
    ]) {
      expect(_intentOf(key), isA<ActivateIntent>(), reason: key.debugName);
    }
  });

  test('the arrows, Enter and Space keep Flutter\'s meaning', () {
    for (final key in [
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.space,
    ]) {
      expect(_intentOf(key), isNull, reason: key.debugName);
    }
  });
}
