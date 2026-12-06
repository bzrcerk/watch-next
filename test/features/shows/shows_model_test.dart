import 'package:flutter_test/flutter_test.dart';
import 'package:watch_next_f/core/api/api_exception.dart';
import 'package:watch_next_f/features/shows/fake_shows_repository.dart';
import 'package:watch_next_f/features/shows/show.dart';
import 'package:watch_next_f/features/shows/shows_model.dart';

void main() {
  // Test 3
  test('search with the fake fills items', () async {
    final model = ShowsModel(FakeShowsRepository());

    await model.search('breaking');

    expect(model.items.map((s) => s.name), ['Breaking Bad']);
    expect(model.loading, isFalse);
    expect(model.error, isNull);
  });

  // Test 4
  test('search with a failing fake sets NoConnectionException', () async {
    final model = ShowsModel(FakeShowsRepository(fail: true));

    await model.search('breaking');

    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  test('an empty query clears items without calling the repository', () async {
    final model = ShowsModel(FakeShowsRepository(fail: true));

    await model.search('   ');

    expect(model.items, isEmpty);
    expect(model.error, isNull);
  });

  // R16, R20
  test('visibleItems hides ended shows only when asked', () async {
    final model = ShowsModel(FakeShowsRepository());
    await model.search('e'); // Breaking Bad, Game of Thrones (ended), Severance

    expect(model.visibleItems(hideEnded: false), hasLength(3));
    expect(model.visibleItems(hideEnded: true).map((s) => s.name), [
      'Severance',
    ]);
    expect(model.items, hasLength(3)); // items itself is never filtered
  });

  test(
    'fromCache comes from the repository and resets on a new search',
    () async {
      final model = ShowsModel(_CachedRepository());

      await model.search('breaking');
      expect(model.fromCache, isTrue);

      await model.search('');
      expect(model.fromCache, isFalse);
    },
  );
}

// Answers as HttpShowsRepository does when offline with a saved search.
class _CachedRepository extends FakeShowsRepository {
  @override
  Future<({List<Show> items, bool fromCache})> search(String query) async =>
      (items: (await super.search(query)).items, fromCache: true);
}
