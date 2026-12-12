import 'show.dart';

typedef SearchResult = ({List<Show> items, bool fromCache});

abstract interface class ShowsRepository {
  Future<SearchResult> search(String query);

  Future<Show> getById(int id);
}
