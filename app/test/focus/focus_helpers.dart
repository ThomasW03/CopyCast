import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The label of the [TvFocusable] that has the focus, or null.
String? focusedLabel() {
  final context = FocusManager.instance.primaryFocus?.context;
  return context?.findAncestorWidgetOfExactType<TvFocusable>()?.label;
}

/// Presses and releases [key], then lets the screen settle.
Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
  final physicalKey = _physicalKeys[key];
  if (physicalKey == null) {
    await tester.sendKeyEvent(key);
  } else {
    await tester.sendKeyEvent(key, platform: 'windows', physicalKey: physicalKey);
  }
  await tester.pumpAndSettle();
}

/// The test key simulator knows no physical key for these remote keys on its
/// default platform, so the Back key of a Windows keyboard is used.
/// The Android Back key (`goBack`) cannot be simulated on any platform: it
/// is checked in the shortcut table instead (tv_shortcuts_test.dart).
final _physicalKeys = <LogicalKeyboardKey, PhysicalKeyboardKey>{
  LogicalKeyboardKey.browserBack: PhysicalKeyboardKey.browserBack,
};
