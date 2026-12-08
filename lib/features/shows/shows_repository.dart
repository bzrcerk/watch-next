import 'show.dart';

// The answer of a search. fromCache is true when TVMaze could not be reached
// and the items are the last good result saved on the device (R30).
typedef SearchResult = ({List<Show> items, bool fromCache});

// R7: ShowsModel and the screens only know this interface.
// main.dart picks the real one (HttpShowsRepository) or the fake one
// (FakeShowsRepository, with --dart-define=USE_FAKES=true).
abstract interface class ShowsRepository {
  Future<SearchResult> search(String query);

  Future<Show> getById(int id);
}
