import 'dart:io';

/// Video extensions the demo library uses.
const _videoExtensions = {'.mov', '.m4v', '.mkv', '.mp4'};

/// The demo library is installed at the root of the repository by
/// `scripts/fetch-demo-library.py`. The spike lives two folders below it.
/// The path is made absolute because libmpv does not resolve it from the
/// same folder as the app.
final _moviesFolder = Directory('../../demo-library/movies').absolute;

/// Returns the movies found in the demo library, sorted by name.
List<File> listDemoMovies() {
  if (!_moviesFolder.existsSync()) return [];
  final movies = _moviesFolder
      .listSync()
      .whereType<File>()
      .where((file) => _videoExtensions.any(file.path.toLowerCase().endsWith))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  return movies;
}

/// The file name without its folder.
String fileName(File file) => file.uri.pathSegments.last;
