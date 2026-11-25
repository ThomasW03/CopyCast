import 'dart:io';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import 'library_folder.dart';
import 'player_page.dart';
import 'probe_page.dart';

/// Throwaway spike: does media_kit (libmpv) play the demo library?
///
/// `flutter run -d windows`                      -> manual player
/// `flutter run -d windows --dart-entrypoint-args=--probe` -> automatic checks
void main(List<String> arguments) {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  final files = listDemoMovies();
  final probing = arguments.contains('--probe');
  runApp(MaterialApp(
    title: 'media_kit spike',
    theme: ThemeData.dark(useMaterial3: true),
    home: probing
        ? ProbePage(files: files, resultsFile: File('spike-results.json'))
        : PlayerPage(files: files),
  ));
}
