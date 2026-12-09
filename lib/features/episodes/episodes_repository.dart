import 'episode.dart';

// R7: EpisodesModel only knows this interface.
// main.dart picks the real one (HttpEpisodesRepository) or the fake one
// (FakeEpisodesRepository, with --dart-define=USE_FAKES=true).
abstract interface class EpisodesRepository {
  // Every episode of one show, in TVMaze's order (season, then number).
  Future<List<Episode>> getByShow(int showId);
}
