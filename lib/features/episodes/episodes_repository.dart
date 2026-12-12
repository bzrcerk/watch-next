import 'episode.dart';

abstract interface class EpisodesRepository {
  Future<List<Episode>> getByShow(int showId);
}
