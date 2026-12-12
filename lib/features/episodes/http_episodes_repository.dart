import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'episode.dart';
import 'episodes_repository.dart';

class HttpEpisodesRepository implements EpisodesRepository {
  HttpEpisodesRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Episode>> getByShow(int showId) async {
    final body = await _api.get('/shows/$showId/episodes');
    return _parseEpisodes(body);
  }
}

List<Episode> _parseEpisodes(Object? body) {
  try {
    return [
      for (final json in body as List)
        Episode.fromJson(json as Map<String, dynamic>),
    ];
  } on TypeError catch (e) {
    throw BadResponseException('episodes: $e');
  } on FormatException catch (e) {
    throw BadResponseException('episodes: ${e.message}');
  }
}
