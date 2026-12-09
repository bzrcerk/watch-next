import '../../core/api/api_exception.dart';
import 'episode.dart';
import 'episodes_repository.dart';

// R7: episodes without network. Used with --dart-define=USE_FAKES=true
// (main.dart) and in the tests.
// Deterministic: the same four episodes for every show, so every fake show
// has an Episodes screen. `fail: true` throws NoConnectionException.
class FakeEpisodesRepository implements EpisodesRepository {
  FakeEpisodesRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;

  static final _episodes = [
    Episode(
      id: 1,
      season: 1,
      number: 1,
      name: 'Pilot',
      airdate: DateTime(2008, 1, 20),
      runtime: 60,
      rating: 8.2,
      summary: '<p>The first episode.</p>',
    ),
    Episode(
      id: 2,
      season: 1,
      number: 2,
      name: 'The Second One',
      airdate: DateTime(2008, 1, 27),
      runtime: 60,
    ),
    Episode(
      id: 3,
      season: 2,
      number: 1,
      name: 'A New Season',
      airdate: DateTime(2009, 3, 8),
      runtime: 60,
    ),
    const Episode(id: 4, season: 2, name: 'Behind the Scenes'),
  ];

  @override
  Future<List<Episode>> getByShow(int showId) async {
    await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
    return _episodes;
  }
}
