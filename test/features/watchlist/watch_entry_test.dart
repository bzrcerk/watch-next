import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:watch_next_f/features/watchlist/watch_entry.dart';
import 'package:watch_next_f/features/watchlist/watch_status.dart';

// Shape of one item from GET /api/v1/watchlist on MockAPI.
const _entry = '''
{
  "id": "1",
  "showId": 169,
  "showName": "Breaking Bad",
  "posterUrl": "https://static.tvmaze.com/uploads/images/medium_portrait/501/1253519.jpg",
  "status": "watching",
  "season": 2,
  "episode": 5,
  "totalEpisodes": 62,
  "rating": 9,
  "startedAt": "2026-11-01T00:00:00.000Z",
  "finishedAt": null,
  "note": ""
}
''';

Map<String, dynamic> _json() => jsonDecode(_entry) as Map<String, dynamic>;

void main() {
  // Test 9
  test('fromJson parses MockAPI JSON and toJson round-trips', () {
    final entry = WatchEntry.fromJson(_json());

    expect(entry.id, '1');
    expect(entry.showId, 169);
    expect(entry.status, WatchStatus.watching);
    expect(entry.startedAt, DateTime.utc(2026, 11, 1));
    expect(entry.finishedAt, isNull);
    expect(entry.progress, closeTo(5 / 62, 1e-9));
    expect(entry.isFinished, isFalse);

    expect(WatchEntry.fromJson(entry.toJson()).toJson(), entry.toJson());
  });

  // Test 10
  test('fromJson with a wrong type throws TypeError', () {
    final json = _json()..['showId'] = '169';

    expect(() => WatchEntry.fromJson(json), throwsA(isA<TypeError>()));
  });

  test('progress is null without totalEpisodes; completed is finished', () {
    final entry = WatchEntry.fromJson(_json()..['totalEpisodes'] = 0);

    expect(entry.progress, isNull);
    expect(entry.copyWith(status: WatchStatus.completed).isFinished, isTrue);
  });
}
