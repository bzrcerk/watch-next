import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'show.dart';
import 'shows_repository.dart';

// R7, R15: TVMaze. Search answers a list of {score, show}; detail is one show
// and an unknown id gives 404 (ApiClient turns it into NotFoundException).
class HttpShowsRepository implements ShowsRepository {
  HttpShowsRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Show>> search(String query) async {
    final body = await _api.get('/search/shows', query: {'q': query});
    return _parse(
      () => [
        for (final hit in body as List)
          _show((hit as Map<String, dynamic>)['show']),
      ],
    );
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
