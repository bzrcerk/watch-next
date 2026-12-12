import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_field.dart';
import 'show.dart';
import 'shows_cache.dart';
import 'shows_repository.dart';

class HttpShowsRepository implements ShowsRepository {
  HttpShowsRepository(this._api, this._cache);

  final ApiClient _api;
  final ShowsCache _cache;

  @override
  Future<SearchResult> search(String query) async {
    try {
      final body = await _api.get('/search/shows', query: {'q': query});
      final items = _parseSearch(body);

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
    return _parseShow(body);
  }
}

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
    throw badBody('shows', e);
  }
}

Show _parseShow(Object? body) {
  try {
    return Show.fromJson(body as Map<String, dynamic>);
  } on TypeError catch (e) {
    throw badBody('shows', e);
  }
}
