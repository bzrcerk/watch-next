import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'show.dart';
import 'shows_cache.dart';
import 'shows_repository.dart';

// R7, R15, R30: the real catalogue, TVMaze.
// Built in: main.dart. Used by: ShowsModel (through ShowsRepository).
// Uses: ApiClient for the network, ShowsCache for the offline copy.
class HttpShowsRepository implements ShowsRepository {
  HttpShowsRepository(this._api, this._cache);

  final ApiClient _api;
  final ShowsCache _cache;

  @override
  Future<SearchResult> search(String query) async {
    try {
      // 1. Ask TVMaze: GET /search/shows?q=<query>
      final body = await _api.get('/search/shows', query: {'q': query});
      final items = _parseSearch(body);

      // 2. A good answer: save it for the next time we are offline.
      await _cache.write(query, items);
      return (items: items, fromCache: false);
    } on NoConnectionException {
      // 3. Offline: the saved answer for this query, if there is one.
      final saved = await _cache.read(query);
      if (saved == null) rethrow; // nothing saved → "No connection" screen
      return (items: saved, fromCache: true);
    }
  }

  @override
  Future<Show> getById(int id) async {
    // GET /shows/{id}; an unknown id → 404 → NotFoundException (ApiClient).
    final body = await _api.get('/shows/$id');
    return _parseShow(body);
  }
}

// TVMaze search answers a list of {score, show}: take `show` out of each.
// R15: a body of the wrong shape becomes BadResponseException, never a
// TypeError on a screen.
List<Show> _parseSearch(Object? body) {
  try {
    final hits = body as List;
    final shows = <Show>[];
    for (final hit in hits) {
      final showJson = (hit as Map<String, dynamic>)['show'];
      shows.add(Show.fromJson(showJson as Map<String, dynamic>));
    }
    return shows;
  } on TypeError catch (e) {
    throw BadResponseException('shows: $e');
  } on FormatException catch (e) {
    throw BadResponseException('shows: ${e.message}'); // a bad date
  }
}

Show _parseShow(Object? body) {
  try {
    return Show.fromJson(body as Map<String, dynamic>);
  } on TypeError catch (e) {
    throw BadResponseException('shows: $e');
  } on FormatException catch (e) {
    throw BadResponseException('shows: ${e.message}');
  }
}
