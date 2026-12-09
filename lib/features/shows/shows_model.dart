import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'show.dart';
import 'shows_repository.dart';

// R17: the state of the Shows tab: query, items, loading, error, fromCache.
// Created in: main.dart (ChangeNotifierProvider).
// Used by: ShowsScreen (watch in build, read in callbacks).
// Uses: ShowsRepository (real or fake, chosen in main.dart).
// No BuildContext, Navigator or SnackBar in here.
class ShowsModel extends ChangeNotifier {
  ShowsModel(this._repository);

  final ShowsRepository _repository;

  String _query = '';
  List<Show> _items = const [];
  bool _loading = false;
  ApiException? _error;
  bool _fromCache = false;
  bool _disposed = false;

  String get query => _query;
  List<Show> get items => _items;
  bool get loading => _loading;
  ApiException? get error => _error;
  bool get fromCache => _fromCache;

  // R16, R20: the list the screen shows. hideEnded comes from SettingsModel
  // ("Hide ended shows"); `items` itself is never filtered.
  List<Show> visibleItems({required bool hideEnded}) {
    if (!hideEnded) return _items;
    return _items.where((show) => show.isRunning).toList();
  }

  // Called by ShowsScreen after the debounce or on Done.
  Future<void> search(String text) async {
    final query = text.trim();
    _query = query;
    _error = null;
    _fromCache = false;

    // An empty field: nothing to ask, back to "Search for a series".
    if (query.isEmpty) {
      _items = const [];
      _loading = false;
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();
    try {
      final result = await _repository.search(query);
      if (_isOutdated(query)) return;
      _items = result.items;
      _fromCache = result.fromCache;
    } on ApiException catch (e) {
      if (_isOutdated(query)) return;
      _error = e;
      // F10: the screen says "Something went wrong"; the log says which field.
      if (kDebugMode && e is BadResponseException) log(e.detail, name: 'api');
    }
    _loading = false;
    notifyListeners();
  }

  // Retry button, pull to refresh, the stale banner: the same query again.
  Future<void> retry() => search(_query);

  // R12: the answer came too late: the model is gone (the screen was left),
  // or the user typed something newer meanwhile.
  bool _isOutdated(String query) => _disposed || query != _query;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
