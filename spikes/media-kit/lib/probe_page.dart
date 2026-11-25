import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'library_folder.dart';
import 'probe.dart';

/// Runs the probe on every movie of the demo library, writes the results to
/// a JSON file and closes the app.
class ProbePage extends StatefulWidget {
  const ProbePage({super.key, required this.files, required this.resultsFile});

  final List<File> files;
  final File resultsFile;

  @override
  State<ProbePage> createState() => _ProbePageState();
}

class _ProbePageState extends State<ProbePage> {
  final _log = <String>[];

  @override
  void initState() {
    super.initState();
    _runAll();
  }

  Future<void> _runAll() async {
    final subtitles = writeSampleSubtitles();
    final results = <Map<String, Object?>>[];
    for (final movie in widget.files) {
      _add('probing ${fileName(movie)}');
      results.add(await _probeSafely(movie, subtitles));
    }
    widget.resultsFile.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(results));
    _add('done: ${widget.resultsFile.absolute.path}');
    exit(0);
  }

  Future<Map<String, Object?>> _probeSafely(File movie, File subtitles) async {
    try {
      return await probeMovie(movie, subtitles);
    } catch (error) {
      return {'file': fileName(movie), 'crashed': '$error'};
    }
  }

  void _add(String line) => setState(() => _log.add(line));

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: ListView(children: [for (final line in _log) Text(line)]));
  }
}
