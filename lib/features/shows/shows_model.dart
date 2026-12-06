import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'show.dart';
import 'shows_repository.dart';

// R17: owns loading / error / items. No BuildContext, Navigator or SnackBar.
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

  // R16, R20: the list the screen shows; the setting comes from SettingsModel.
  List<Show> visibleItems({required bool hideEnded}) => hideEnded
      ? [
          for (final show in _items)
            if (show.isRunning) show,
        ]
      : _items;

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
      // R12: the screen is gone, or a newer search started meanwhile.
      if (_disposed || query != _query) return;
      _items = result.items;
      _fromCache = result.fromCache;
    } on ApiException catch (e) {
      if (_disposed || query != _query) return;
      _error = e;
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> retry() => search(_query);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
