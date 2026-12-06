import 'show.dart';

// R7: screens and ShowsModel only know this interface; main.dart picks
// HttpShowsRepository or FakeShowsRepository.
abstract interface class ShowsRepository {
  // fromCache: true when TVMaze could not be reached and the items are the
  // last good result saved on the device (R30).
  Future<({List<Show> items, bool fromCache})> search(String query);

  Future<Show> getById(int id);
}
