import 'package:flutter_test/flutter_test.dart';
import 'package:watch_next_f/core/api/api_exception.dart';
import 'package:watch_next_f/features/episodes/episodes_model.dart';
import 'package:watch_next_f/features/episodes/fake_episodes_repository.dart';

void main() {
  test('load with the fake fills items', () async {
    final model = EpisodesModel(FakeEpisodesRepository(), showId: 169);

    await model.load();

    expect(model.items, hasLength(4));
    expect(model.items.first.code, 'S01E01');
    expect(model.loading, isFalse);
    expect(model.error, isNull);
  });

  test('load with a failing fake sets NoConnectionException', () async {
    final model = EpisodesModel(
      FakeEpisodesRepository(fail: true),
      showId: 169,
    );

    await model.load();

    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  // R12: no notifyListeners after dispose (that would throw).
  test('an answer after dispose is ignored', () async {
    final model = EpisodesModel(
      FakeEpisodesRepository(delay: const Duration(milliseconds: 10)),
      showId: 169,
    );

    final loading = model.load();
    model.dispose();
    await loading;
  });
}
