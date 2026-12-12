import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'watch_entry.dart';
import 'watch_status.dart';
import 'watchlist_repository.dart';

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

  List<WatchEntry> get sorted {
    final copy = [..._items];
    copy.sort(
      (a, b) => a.showName.toLowerCase().compareTo(b.showName.toLowerCase()),
    );
    return copy;
  }

  bool contains(int showId) => _items.any((e) => e.showId == showId);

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

  Future<WatchEntry?> update(WatchEntry entry) async {
    if (_saving) return null;
    _setSaving(true);
    try {
      final updated = await _repository.update(entry);
      _items = [for (final e in _items) e.id == updated.id ? updated : e];
      return updated;
    } on NotFoundException {
      _items = _items.where((e) => e.id != entry.id).toList();
      rethrow;
    } finally {
      _setSaving(false);
    }
  }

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

  Future<bool> delete(String id) async {
    if (_saving) return false;
    _setSaving(true);
    try {
      try {
        await _repository.delete(id);
      } on NotFoundException {
        _items = _items.where((e) => e.id != id).toList();
        return true;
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
