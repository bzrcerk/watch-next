import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'watch_entry.dart';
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

  // F5: the join of both resources: the user's entry for a TVMaze show, or
  // null. Used by WatchProgressLine on ShowDetailScreen (Shows, Nikita).
  WatchEntry? entryFor(int showId) {
    for (final entry in _items) {
      if (entry.showId == showId) return entry;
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
      // F10: the screen says "Something went wrong"; the log says which field.
      if (kDebugMode && e is BadResponseException) log(e.detail, name: 'api');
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
      _removeLocally(entry.id);
      rethrow;
    } finally {
      _setSaving(false);
    }
  }

  // True when the server deleted it, false when nothing was sent.
  Future<bool> delete(String id) async {
    if (_saving) return false;
    _setSaving(true);
    try {
      await _repository.delete(id);
      _items = _items.where((e) => e.id != id).toList();
      return true;
    } on NotFoundException {
      _removeLocally(id);
      rethrow;
    } finally {
      _setSaving(false);
    }
  }

  // F10: a 404 means the server no longer has it, so the list drops it too
  // (the list shows the server's answer, R23). The screen still gets the error.
  void _removeLocally(String id) {
    _items = _items.where((e) => e.id != id).toList();
  }

  void _setSaving(bool value) {
    _saving = value;
    notifyListeners();
  }
}
