import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'show.dart';
import 'shows_repository.dart';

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

  List<Show> visibleItems({required bool hideEnded}) {
    if (!hideEnded) return _items;
    return _items.where((show) => show.isRunning).toList();
  }

  Future<void> search(String text) async {
    final query = text.trim();
    _query = query;
    _error = null;
    _fromCache = false;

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
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> retry() => search(_query);

  bool _isOutdated(String query) => _disposed || query != _query;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
