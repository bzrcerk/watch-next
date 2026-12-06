import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'watch_entry.dart';
import 'watchlist_repository.dart';

// R17: owns items / loading / error / saving. No BuildContext, Navigator or
// SnackBar: create / update / delete rethrow ApiException and the screen
// shows it.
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

  // R16: a sorted copy; `items` itself is never reordered.
  List<WatchEntry> get sorted => [..._items]
    ..sort(
      (a, b) => a.showName.toLowerCase().compareTo(b.showName.toLowerCase()),
    );

  bool contains(int showId) => _items.any((e) => e.showId == showId);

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

  // create / update return the server's answer, delete returns true; all return
  // null / false when nothing was sent: a request is already in flight (double
  // tap = one request, R26) or the show is already in the list.
  Future<WatchEntry?> create(WatchEntry entry) {
    if (contains(entry.showId)) return Future.value();
    return _save(() async {
      final created = await _repository.create(entry);
      _items = [..._items, created];
      return created;
    });
  }

  Future<WatchEntry?> update(WatchEntry entry) => _save(() async {
    final updated = await _repository.update(entry);
    _items = [for (final e in _items) e.id == updated.id ? updated : e];
    return updated;
  });

  Future<bool> delete(String id) async =>
      await _save(() async {
        await _repository.delete(id);
        _items = [
          for (final e in _items)
            if (e.id != id) e,
        ];
        return true;
      }) ??
      false;

  Future<T?> _save<T>(Future<T> Function() request) async {
    if (_saving) return null;
    _saving = true;
    notifyListeners();
    try {
      return await request();
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
