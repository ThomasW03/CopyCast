import 'package:copycast_app/api/api.dart';
import 'package:copycast_app/features/library/media_format.dart';
import 'package:copycast_app/features/library/media_search.dart';
import 'package:flutter_test/flutter_test.dart';

MediaItem _movie(int id, String title, {int? year}) {
  return MediaItem(id: id, kind: MediaKind.movie, title: title, year: year, durationMs: 1000);
}

void main() {
  final items = [_movie(1, 'Big Buck Bunny'), _movie(2, 'Sintel'), _movie(3, 'Été indien')];

  group('search', () {
    test('an empty query keeps every item, in order', () {
      expect(searchMedia(items, '  '), items);
    });

    test('a part of the title is enough, whatever the case', () {
      expect(searchMedia(items, 'BUNNY').map((item) => item.id), [1]);
      expect(searchMedia(items, 'in').map((item) => item.id), [2, 3]);
    });

    test('accents are ignored on both sides', () {
      expect(searchMedia(items, 'ete').map((item) => item.id), [3]);
      expect(searchMedia(items, 'sîntel').map((item) => item.id), [2]);
    });

    test('nothing matches: an empty list', () {
      expect(searchMedia(items, 'matrix'), isEmpty);
    });
  });

  group('format', () {
    test('a length reads in hours and minutes', () {
      expect(formatDuration(const Duration(minutes: 99)), '1 h 39 min');
      expect(formatDuration(const Duration(hours: 2)), '2 h');
      expect(formatDuration(const Duration(seconds: 596)), '9 min');
      expect(formatDuration(const Duration(seconds: 42)), '42 s');
    });

    test('a screen reader hears the title, then the year when known', () {
      expect(mediaLabel(_movie(1, 'Sintel', year: 2010)), 'Sintel, 2010');
      expect(mediaLabel(_movie(1, 'Sintel')), 'Sintel');
    });
  });
}
