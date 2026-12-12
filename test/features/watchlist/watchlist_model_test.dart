import 'package:flutter_test/flutter_test.dart';
import 'package:watch_next_f/core/api/api_exception.dart';
import 'package:watch_next_f/features/watchlist/fake_watchlist_repository.dart';
import 'package:watch_next_f/features/watchlist/watch_entry.dart';
import 'package:watch_next_f/features/watchlist/watch_status.dart';
import 'package:watch_next_f/features/watchlist/watchlist_model.dart';

WatchEntry _newEntry(int showId, String name) => WatchEntry(
  id: '',
  showId: showId,
  showName: name,
  status: WatchStatus.planned,
  season: 1,
  episode: 0,
  startedAt: DateTime(2026, 12, 6),
  note: '',
);

void main() {
  // Test 11
  test(
    'load with the fake fills items; sorted does not reorder items',
    () async {
      final model = WatchlistModel(FakeWatchlistRepository());

      await model.load();

      expect(model.items, hasLength(2));
      expect(model.loading, isFalse);
      expect(model.error, isNull);

      await model.create(_newEntry(82, 'Game of Thrones'));
      expect(model.sorted.map((e) => e.showName), [
        'Breaking Bad',
        'Game of Thrones',
        'Severance',
      ]);
      expect(model.items.last.showName, 'Game of Thrones');
    },
  );

  // Test 12
  test('load with a failing fake sets NoConnectionException', () async {
    final model = WatchlistModel(FakeWatchlistRepository(fail: true));

    await model.load();

    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  // Test 13
  test('contains: a show cannot be added twice', () async {
    final model = WatchlistModel(FakeWatchlistRepository());
    await model.load();

    expect(model.contains(82), isFalse);
    expect(await model.create(_newEntry(82, 'Game of Thrones')), isNotNull);
    expect(model.contains(82), isTrue);
    expect(await model.create(_newEntry(82, 'Game of Thrones')), isNull);
    expect(model.items.where((e) => e.showId == 82), hasLength(1));
  });

  test(
    'double tap sends one request; update and delete change items',
    () async {
      final model = WatchlistModel(
        FakeWatchlistRepository(delay: const Duration(milliseconds: 10)),
      );
      await model.load();

      final first = model.create(_newEntry(82, 'Game of Thrones'));
      expect(model.saving, isTrue);
      expect(await model.create(_newEntry(1, 'Other')), isNull);
      expect((await first)?.id, isNotEmpty);
      expect(model.items, hasLength(3));

      final severance = model.items.firstWhere((e) => e.showId == 44458);
      await model.update(severance.copyWith(episode: 9));
      expect(model.items.firstWhere((e) => e.showId == 44458).episode, 9);

      await model.delete(severance.id);
      expect(model.contains(44458), isFalse);
      expect(model.saving, isFalse);
    },
  );

  // F10: someone deleted the entry on the server already.
  test(
    '404: update drops the entry and rethrows; delete counts as gone',
    () async {
      final repository = FakeWatchlistRepository();
      final model = WatchlistModel(repository);
      await model.load();
      final severance = model.items.firstWhere((e) => e.showId == 44458);
      final breakingBad = model.items.firstWhere((e) => e.showId == 169);
      await repository.delete(severance.id);
      await repository.delete(breakingBad.id);

      await expectLater(
        model.update(severance.copyWith(episode: 9)),
        throwsA(isA<NotFoundException>()),
      );
      expect(model.contains(44458), isFalse);
      expect(model.saving, isFalse);

      expect(await model.delete(breakingBad.id), isTrue);
      expect(model.contains(169), isFalse);
    },
  );

  test('markWatchedUpTo moves the entry; planned becomes watching', () async {
    final model = WatchlistModel(FakeWatchlistRepository());
    await model.load();
    final added = await model.create(_newEntry(82, 'Game of Thrones'));
    expect(added?.status, WatchStatus.planned);

    final moved = await model.markWatchedUpTo(82, season: 2, episode: 3);

    expect(moved?.season, 2);
    expect(moved?.episode, 3);
    expect(moved?.status, WatchStatus.watching);
    expect(model.entryFor(82)?.episode, 3);
  });

  test(
    'markWatchedUpTo keeps completed; a show not in the list → null',
    () async {
      final model = WatchlistModel(FakeWatchlistRepository());
      await model.load();

      final moved = await model.markWatchedUpTo(169, season: 1, episode: 2);
      expect(moved?.status, WatchStatus.completed);
      expect(moved?.season, 1);

      expect(await model.markWatchedUpTo(1, season: 1, episode: 1), isNull);
    },
  );

  test('hasWatched: earlier season, same season up to the episode', () {
    final entry = _newEntry(82, 'x').copyWith(season: 2, episode: 3);
    expect(entry.hasWatched(1, 10), isTrue);
    expect(entry.hasWatched(2, 3), isTrue);
    expect(entry.hasWatched(2, 4), isFalse);
    expect(entry.hasWatched(3, 1), isFalse);
  });
}
