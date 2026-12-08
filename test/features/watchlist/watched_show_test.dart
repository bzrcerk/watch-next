import 'package:flutter_test/flutter_test.dart';
import 'package:watch_next_f/features/shows/schedule.dart';
import 'package:watch_next_f/features/shows/show.dart';
import 'package:watch_next_f/features/watchlist/watch_entry.dart';
import 'package:watch_next_f/features/watchlist/watch_status.dart';
import 'package:watch_next_f/features/watchlist/watched_show.dart';

Show _show({DateTime? ended}) => Show(
  id: 1,
  name: 'Some Show',
  genres: const [],
  schedule: const Schedule(time: '', days: []),
  url: 'https://www.tvmaze.com/shows/1',
  premiered: DateTime(2020),
  ended: ended,
);

WatchEntry _entry(WatchStatus status, {int? total}) => WatchEntry(
  id: '1',
  showId: 1,
  showName: 'Some Show',
  status: status,
  season: 2,
  episode: 5,
  totalEpisodes: total,
  startedAt: DateTime(2026),
  note: '',
);

void main() {
  final running = _show();
  final ended = _show(ended: DateTime(2024));

  test('not in the watchlist: nothing to show', () {
    final none = WatchedShow(running, null);
    expect(none.progressLabel, isNull);
    expect(none.airingNote, isNull);
  });

  test('progressLabel: percent only when the total is known', () {
    expect(
      WatchedShow(
        running,
        _entry(WatchStatus.watching, total: 20),
      ).progressLabel,
      'S2 · E5 · watching · 25 %',
    );
    expect(
      WatchedShow(running, _entry(WatchStatus.watching)).progressLabel,
      'S2 · E5 · watching',
    );
  });

  test('airingNote joins the user status with the catalogue status', () {
    final completed = _entry(WatchStatus.completed);
    final watching = _entry(WatchStatus.watching);
    final dropped = _entry(WatchStatus.dropped);

    expect(
      WatchedShow(running, completed).airingNote,
      'Still airing: new episodes may come',
    );
    expect(
      WatchedShow(ended, watching).airingNote,
      'Ended: every episode is out',
    );
    expect(WatchedShow(ended, completed).airingNote, isNull);
    expect(WatchedShow(running, watching).airingNote, isNull);
    expect(WatchedShow(ended, dropped).airingNote, isNull);
  });
}
