import '../../core/api/api_client.dart';
import '../../core/api/json_field.dart';
import 'watch_entry.dart';
import 'watchlist_repository.dart';

class HttpWatchlistRepository implements WatchlistRepository {
  HttpWatchlistRepository(this._api);

  static const _path = '/api/v1/watchlist';

  final ApiClient _api;

  @override
  Future<List<WatchEntry>> getAll() async {
    final body = await _api.get(_path);
    return _parseList(body);
  }

  @override
  Future<WatchEntry> getById(String id) async {
    final body = await _api.get('$_path/$id');
    return _parseEntry(body);
  }

  @override
  Future<WatchEntry> create(WatchEntry entry) async {
    final json = entry.toJson();
    json.remove('id');
    final body = await _api.post(_path, json);
    return _parseEntry(body);
  }

  @override
  Future<WatchEntry> update(WatchEntry entry) async {
    final body = await _api.put('$_path/${entry.id}', entry.toJson());
    return _parseEntry(body);
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete('$_path/$id');
  }
}

List<WatchEntry> _parseList(Object? body) {
  try {
    final list = body as List;
    return [
      for (final json in list)
        WatchEntry.fromJson(json as Map<String, dynamic>),
    ];
  } on TypeError catch (e) {
    throw badBody('watchlist', e);
  }
}

WatchEntry _parseEntry(Object? body) {
  try {
    return WatchEntry.fromJson(body as Map<String, dynamic>);
  } on TypeError catch (e) {
    throw badBody('watchlist', e);
  }
}
