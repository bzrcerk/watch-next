import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'show.dart';
import 'shows_cache.dart';
import 'shows_repository.dart';

// R7, R15: TVMaze. Search answers a list of {score, show}; detail is one show
// and an unknown id gives 404 (ApiClient turns it into NotFoundException).
// R30: every good search is saved; with no connection the saved one is
// returned with fromCache: true.
class HttpShowsRepository implements ShowsRepository {
  HttpShowsRepository(this._api, this._cache);

  final ApiClient _api;
  final ShowsCache _cache;

  @override
  Future<({List<Show> items, bool fromCache})> search(String query) async {
    try {
      final body = await _api.get('/search/shows', query: {'q': query});
      final items = _parse(
        () => [
          for (final hit in body as List)
            _show((hit as Map<String, dynamic>)['show']),
        ],
      );
      await _cache.write(query, items);
      return (items: items, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.read(query);
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  @override
  Future<Show> getById(int id) async {
    final body = await _api.get('/shows/$id');
    return _parse(() => _show(body));
  }
}

Show _show(Object? json) => Show.fromJson(json as Map<String, dynamic>);

// R15: a body of the wrong shape never reaches a screen as a TypeError.
// TypeError: a failed cast; FormatException: a date DateTime.parse cannot read.
T _parse<T>(T Function() parse) {
  try {
    return parse();
  } on TypeError catch (e) {
    throw BadResponseException('shows: $e');
  } on FormatException catch (e) {
    throw BadResponseException('shows: ${e.message}');
  }
}
