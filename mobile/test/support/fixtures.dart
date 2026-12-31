import 'dart:convert';
import 'dart:io';

/// Reads a file of `contracts/fixtures/`. Tests run from the `mobile/` folder.
Object? readFixture(String name) => jsonDecode(readFixtureText(name));

/// The same file as text, as the daemon sends it.
String readFixtureText(String name) {
  return File('../contracts/fixtures/$name.json').readAsStringSync();
}
