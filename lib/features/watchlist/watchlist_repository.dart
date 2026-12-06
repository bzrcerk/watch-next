import 'watch_entry.dart';

// R7: screens and WatchlistModel only know this interface; main.dart picks
// HttpWatchlistRepository or FakeWatchlistRepository.
abstract interface class WatchlistRepository {
  Future<List<WatchEntry>> getAll();

  Future<WatchEntry> getById(String id);

  // The returned entry carries the id the backend assigned.
  Future<WatchEntry> create(WatchEntry entry);

  Future<WatchEntry> update(WatchEntry entry);

  Future<void> delete(String id);
}
