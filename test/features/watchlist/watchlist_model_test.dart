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

  // F5
  test('entryFor joins a TVMaze show id to its WatchEntry', () async {
    final model = WatchlistModel(FakeWatchlistRepository());
    await model.load();

    expect(model.entryFor(169)?.showName, 'Breaking Bad');
    expect(model.entryFor(82), isNull);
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

  // F10: 404 = deleted on the server → the error reaches the screen and the
  // list drops the entry (it shows the server's answer).
  test('update of an entry deleted on the server → 404, removed', () async {
    final repository = FakeWatchlistRepository();
    final model = WatchlistModel(repository);
    await model.load();
    final entry = model.items.first;
    await repository.delete(entry.id); // someone else deleted it

    await expectLater(
      model.update(entry.copyWith(episode: 1)),
      throwsA(isA<NotFoundException>()),
    );
    expect(model.items.where((e) => e.id == entry.id), isEmpty);
    expect(model.saving, isFalse);
  });
}
