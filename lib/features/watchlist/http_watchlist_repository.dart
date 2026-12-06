import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'watch_entry.dart';
import 'watchlist_repository.dart';

// R8, R15: MockAPI `watchlist` resource. Statuses (201 on create, 200 on
// delete) are checked by ApiClient; see docs/postman_mockapi_*.png.
class HttpWatchlistRepository implements WatchlistRepository {
  HttpWatchlistRepository(this._api);

  static const _path = '/api/v1/watchlist';

  final ApiClient _api;

  @override
  Future<List<WatchEntry>> getAll() async {
    final body = await _api.get(_path);
    return _parse(() => [for (final e in body as List) _entry(e)]);
  }

  @override
  Future<WatchEntry> getById(String id) async {
    final body = await _api.get('$_path/$id');
    return _parse(() => _entry(body));
  }

  @override
  Future<WatchEntry> create(WatchEntry entry) async {
    // MockAPI generates the id; sending "" would store it as the id.
    final body = await _api.post(_path, entry.toJson()..remove('id'));
    return _parse(() => _entry(body));
  }

  @override
  Future<WatchEntry> update(WatchEntry entry) async {
    final body = await _api.put('$_path/${entry.id}', entry.toJson());
    return _parse(() => _entry(body));
  }

  @override
  Future<void> delete(String id) => _api.delete('$_path/$id');
}

WatchEntry _entry(Object? json) =>
    WatchEntry.fromJson(json as Map<String, dynamic>);

// R15: a body of the wrong shape never reaches a screen as a TypeError.
// TypeError: a failed cast; ArgumentError: an unknown status name;
// FormatException: a date DateTime.parse cannot read.
T _parse<T>(T Function() parse) {
  try {
    return parse();
  } on TypeError catch (e) {
    throw BadResponseException('watchlist: $e');
  } on ArgumentError catch (e) {
    throw BadResponseException('watchlist: ${e.message}');
  } on FormatException catch (e) {
    throw BadResponseException('watchlist: ${e.message}');
  }
}
