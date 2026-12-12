import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'watch_entry.dart';
import 'watch_status.dart';
import 'watchlist_repository.dart';

// R17: the state of the watchlist: items, loading, error, saving.
// Created in: main.dart (ChangeNotifierProvider, load() at start).
// Used by: WatchlistScreen, EntryFormScreen, AddToWatchlistButton (Shows).
// Uses: WatchlistRepository (real or fake, chosen in main.dart).
// No BuildContext, Navigator or SnackBar in here: create / update / delete
// let an ApiException through and the screen shows it.
class WatchlistModel extends ChangeNotifier {
  WatchlistModel(this._repository);

  final WatchlistRepository _repository;

  List<WatchEntry> _items = const [];
  bool _loading = false;
  bool _saving = false;
  ApiException? _error;

  List<WatchEntry> get items => _items;
  bool get loading => _loading;
  bool get saving => _saving;
  ApiException? get error => _error;

  // R16: a sorted copy for the screen; `items` keeps the server's order.
  List<WatchEntry> get sorted {
    final copy = [..._items];
    copy.sort(
      (a, b) => a.showName.toLowerCase().compareTo(b.showName.toLowerCase()),
    );
    return copy;
  }

  // R36: "a show cannot be added twice" (AddToWatchlistButton, create()).
  bool contains(int showId) => _items.any((e) => e.showId == showId);

  // F5: the entry for one catalogue show, or null (used by WatchedShow).
  WatchEntry? entryFor(int showId) {
    for (final e in _items) {
      if (e.showId == showId) return e;
    }
    return null;
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _repository.getAll();
    } on ApiException catch (e) {
      _error = e;
    }
    _loading = false;
    notifyListeners();
  }

  // ---- Saving --------------------------------------------------------------
  // R26: while one request is in flight (`saving`), a second call sends
  // nothing and returns null / false: a double tap = one request.
  // The list changes only after the server answered (R23).

  // Returns the entry the server created (with its id), or null when nothing
  // was sent.
  Future<WatchEntry?> create(WatchEntry entry) async {
    if (_saving) return null;
    if (contains(entry.showId)) return null;
    _setSaving(true);
    try {
      final created = await _repository.create(entry);
      _items = [..._items, created];
      return created;
    } finally {
      _setSaving(false);
    }
  }

  // Returns the entry as the server saved it, or null when nothing was sent.
  Future<WatchEntry?> update(WatchEntry entry) async {
    if (_saving) return null;
    _setSaving(true);
    try {
      final updated = await _repository.update(entry);
      _items = [for (final e in _items) e.id == updated.id ? updated : e];
      return updated;
    } on NotFoundException {
      // F10: deleted elsewhere (another phone). Drop it here too, then let
      // the form say "gone" and go back.
      _items = _items.where((e) => e.id != entry.id).toList();
      rethrow;
    } finally {
      _setSaving(false);
    }
  }

  // Episodes screen, "watched up to here": moves this show's entry to that
  // episode; a planned show becomes watching. Null when the show is not in
  // the watchlist or nothing was sent (R26). Errors go through as in update.
  Future<WatchEntry?> markWatchedUpTo(
    int showId, {
    required int season,
    required int episode,
  }) async {
    final entry = entryFor(showId);
    if (entry == null) return null;
    return update(
      entry.copyWith(
        season: season,
        episode: episode,
        status: entry.status == WatchStatus.planned
            ? WatchStatus.watching
            : null,
      ),
    );
  }

  // True when the entry is gone from the server, false when nothing was
  // sent. A 404 counts as gone: someone deleted it already (F10).
  Future<bool> delete(String id) async {
    if (_saving) return false;
    _setSaving(true);
    try {
      try {
        await _repository.delete(id);
      } on NotFoundException {
        // Already deleted on the server: the result the user wanted.
      }
      _items = _items.where((e) => e.id != id).toList();
      return true;
    } finally {
      _setSaving(false);
    }
  }

  void _setSaving(bool value) {
    _saving = value;
    notifyListeners();
  }
}
