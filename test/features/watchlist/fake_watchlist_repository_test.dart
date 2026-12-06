import 'package:flutter_test/flutter_test.dart';
import 'package:watch_next_f/core/api/api_exception.dart';
import 'package:watch_next_f/features/watchlist/fake_watchlist_repository.dart';
import 'package:watch_next_f/features/watchlist/watch_entry.dart';
import 'package:watch_next_f/features/watchlist/watch_status.dart';

void main() {
  test('create / update / delete work in memory', () async {
    final repo = FakeWatchlistRepository();
    final created = await repo.create(
      WatchEntry(
        id: '',
        showId: 82,
        showName: 'Game of Thrones',
        status: WatchStatus.planned,
        season: 1,
        episode: 0,
        startedAt: DateTime(2026, 12, 6),
        note: '',
      ),
    );
    expect(created.id, isNotEmpty);
    expect(await repo.getAll(), hasLength(3));

    await repo.update(created.copyWith(episode: 3));
    expect((await repo.getById(created.id)).episode, 3);

    await repo.delete(created.id);
    expect(await repo.getAll(), hasLength(2));
    expect(repo.getById(created.id), throwsA(isA<NotFoundException>()));
  });

  test('fail: true throws NoConnectionException', () {
    expect(
      FakeWatchlistRepository(fail: true).getAll(),
      throwsA(isA<NoConnectionException>()),
    );
  });
}
