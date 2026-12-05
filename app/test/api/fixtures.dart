import 'dart:convert';
import 'dart:io';

/// Reads a file of `contracts/fixtures/`. Tests run from the `app/` folder.
Object? readFixture(String name) {
  final file = File('../contracts/fixtures/$name.json');
  return jsonDecode(file.readAsStringSync());
}

/// The same file as text, as the daemon sends it.
String readFixtureText(String name) {
  return File('../contracts/fixtures/$name.json').readAsStringSync();
}
