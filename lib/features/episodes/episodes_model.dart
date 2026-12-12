import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'episode.dart';
import 'episodes_repository.dart';

class EpisodesModel extends ChangeNotifier {
  EpisodesModel(this._repository, {required this.showId});

  final EpisodesRepository _repository;
  final int showId;

  List<Episode> _items = const [];
  bool _loading = false;
  ApiException? _error;
  bool _disposed = false;

  List<Episode> get items => _items;
  bool get loading => _loading;
  ApiException? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final items = await _repository.getByShow(showId);
      if (_disposed) return;
      _items = items;
    } on ApiException catch (e) {
      if (_disposed) return;
      _error = e;
      if (kDebugMode && e is BadResponseException) log(e.detail, name: 'api');
    }
    _loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
