import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'episode.dart';
import 'episodes_repository.dart';

// R7, R15: the real episodes, TVMaze (the same ApiClient as the shows).
// Built in: main.dart. Used by: EpisodesModel (through EpisodesRepository).
class HttpEpisodesRepository implements EpisodesRepository {
  HttpEpisodesRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Episode>> getByShow(int showId) async {
    // GET /shows/{id}/episodes; an unknown id → 404 → NotFoundException.
    final body = await _api.get('/shows/$showId/episodes');
    return _parseEpisodes(body);
  }
}

// R15: a body of the wrong shape becomes BadResponseException, never a
// TypeError on a screen.
List<Episode> _parseEpisodes(Object? body) {
  try {
    return [
      for (final json in body as List)
        Episode.fromJson(json as Map<String, dynamic>),
    ];
  } on TypeError catch (e) {
    throw BadResponseException('episodes: $e');
  } on FormatException catch (e) {
    throw BadResponseException('episodes: ${e.message}'); // a bad date
  }
}
