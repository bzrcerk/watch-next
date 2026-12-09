import 'package:flutter_test/flutter_test.dart';
import 'package:watch_next_f/features/episodes/episode.dart';

// Shape of one item of GET /shows/169/episodes on TVMaze (trimmed).
Map<String, dynamic> _pilot() => {
  'id': 12192,
  'name': 'Pilot',
  'season': 1,
  'number': 1,
  'airdate': '2008-01-20',
  'runtime': 60,
  'rating': {'average': 8},
  'image': {'medium': 'https://static.tvmaze.com/uploads/images/medium.jpg'},
  'summary': '<p>A chemistry <b>teacher</b>.</p>',
};

void main() {
  test('fromJson parses TVMaze JSON; code and summary are derived', () {
    final episode = Episode.fromJson(_pilot());

    expect(episode.id, 12192);
    expect(episode.rating, 8.0); // int 8 in JSON, read as num → double
    expect(episode.airdate, DateTime(2008, 1, 20));
    expect(episode.code, 'S01E01');
    expect(episode.infoLine, '2008-01-20 · 60 min');
    expect(episode.plainSummary, 'A chemistry teacher.');
  });

  test('fromJson with a wrong type throws TypeError', () {
    final json = _pilot()..['season'] = '1';

    expect(() => Episode.fromJson(json), throwsA(isA<TypeError>()));
  });

  test('a special: no number, empty airdate, nulls everywhere', () {
    final json = _pilot()
      ..['number'] = null
      ..['airdate'] = ''
      ..['runtime'] = null
      ..['rating'] = {'average': null}
      ..['image'] = null;
    final episode = Episode.fromJson(json);

    expect(episode.code, 'S01 Special');
    expect(episode.airdate, isNull);
    expect(episode.infoLine, '');
    expect(episode.imageUrl, isNull);
  });

  test('toJson → fromJson round-trips', () {
    final episode = Episode.fromJson(_pilot());
    final again = Episode.fromJson(episode.toJson());

    expect(again.toJson(), episode.toJson());
  });
}
