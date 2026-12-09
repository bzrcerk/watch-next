import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'episode.dart';
import 'episodes_repository.dart';

// R17: the state of the Episodes screen of one show: items, loading, error.
// Created in: main.dart, in the route (one model per opened screen, so it is
// disposed when the screen is left).
// Used by: EpisodesScreen (watch in build, read in callbacks).
// Uses: EpisodesRepository (real or fake, chosen in main.dart).
// No BuildContext, Navigator or SnackBar in here.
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

  // Called in the route's create (main.dart), then by Retry and pull to refresh.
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
      // F10: the screen says "Something went wrong"; the log says which field.
      if (kDebugMode && e is BadResponseException) log(e.detail, name: 'api');
    }
    _loading = false;
    notifyListeners();
  }

  // R12: the answer came after the screen was left → do nothing.
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
