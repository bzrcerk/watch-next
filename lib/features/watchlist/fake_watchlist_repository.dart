import '../../core/api/api_exception.dart';
import 'watch_entry.dart';
import 'watch_status.dart';
import 'watchlist_repository.dart';

// R7: the watchlist without network. Used with --dart-define=USE_FAKES=true
// (main.dart) and in the tests.
// In memory, one list per instance, so every test starts from the same two
// entries. `fail: true` throws NoConnectionException, so the error state can
// be shown offline.
class FakeWatchlistRepository implements WatchlistRepository {
  FakeWatchlistRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;

  int _nextId = 3;

  final _entries = [
    WatchEntry(
      id: '1',
      showId: 169,
      showName: 'Breaking Bad',
      status: WatchStatus.completed,
      season: 5,
      episode: 16,
      totalEpisodes: 62,
      rating: 10,
      startedAt: DateTime(2026, 9, 1),
      finishedAt: DateTime(2026, 10, 15),
      note: 'Rewatch someday',
    ),
    WatchEntry(
      id: '2',
      showId: 44458,
      showName: 'Severance',
      status: WatchStatus.watching,
      season: 1,
      episode: 4,
      startedAt: DateTime(2026, 11, 20),
      note: '',
    ),
  ];

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  int _indexOf(String id) {
    final i = _entries.indexWhere((e) => e.id == id);
    if (i == -1) throw const NotFoundException();
    return i;
  }

  @override
  Future<List<WatchEntry>> getAll() async {
    await _wait();
    return List.unmodifiable(_entries);
  }

  @override
  Future<WatchEntry> getById(String id) async {
    await _wait();
    return _entries[_indexOf(id)];
  }

  @override
  Future<WatchEntry> create(WatchEntry entry) async {
    await _wait();
    final created = entry.copyWith(id: '${_nextId++}');
    _entries.add(created);
    return created;
  }

  @override
  Future<WatchEntry> update(WatchEntry entry) async {
    await _wait();
    _entries[_indexOf(entry.id)] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    _entries.removeAt(_indexOf(id));
  }
}
