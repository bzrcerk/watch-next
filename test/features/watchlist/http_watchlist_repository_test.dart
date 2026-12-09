import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:watch_next_f/core/api/api_client.dart';
import 'package:watch_next_f/core/api/api_exception.dart';
import 'package:watch_next_f/core/storage/secure_store.dart';
import 'package:watch_next_f/features/watchlist/http_watchlist_repository.dart';
import 'package:watch_next_f/features/watchlist/watch_entry.dart';
import 'package:watch_next_f/features/watchlist/watch_status.dart';
import 'package:watch_next_f/features/watchlist/watchlist_model.dart';

class _NoToken implements SecureStore {
  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> writeToken(String token) async {}

  @override
  Future<void> deleteToken() async {}
}

HttpWatchlistRepository _repo(MockClientHandler handler) =>
    HttpWatchlistRepository(
      ApiClient(MockClient(handler), host: 'example.com', store: _NoToken()),
    );

// Shape MockAPI answers with (docs/postman_mockapi_2_post.png).
Map<String, Object?> _json(String id) => {
  'id': id,
  'showId': 169,
  'showName': 'Breaking Bad',
  'posterUrl': null,
  'status': 'watching',
  'season': 1,
  'episode': 3,
  'totalEpisodes': 62,
  'rating': null,
  'startedAt': '2026-12-01T00:00:00.000Z',
  'finishedAt': null,
  'note': '',
};

void main() {
  // Test 14
  test('create → 201 parsed; delete → removed from the list', () async {
    late http.Request posted;
    final repo = _repo((request) async {
      switch ((request.method, request.url.path)) {
        case ('GET', '/api/v1/watchlist'):
          return http.Response(jsonEncode([]), 200);
        case ('POST', '/api/v1/watchlist'):
          posted = request;
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(jsonEncode({...body, 'id': '7'}), 201);
        case ('DELETE', '/api/v1/watchlist/7'):
          return http.Response(jsonEncode(_json('7')), 200);
      }
      return http.Response('"Not found"', 404);
    });
    final model = WatchlistModel(repo);
    await model.load();

    final created = await model.create(
      WatchEntry(
        id: '',
        showId: 169,
        showName: 'Breaking Bad',
        status: WatchStatus.watching,
        season: 1,
        episode: 3,
        startedAt: DateTime.utc(2026, 12, 1),
        note: '',
      ),
    );
    expect(created?.id, '7');
    expect(jsonDecode(posted.body), isNot(contains('id')));
    expect(model.contains(169), isTrue);

    await model.delete('7');
    expect(model.items, isEmpty);
  });

  test('a body of the wrong shape → BadResponseException', () {
    final repo = _repo(
      (_) async => http.Response(
        jsonEncode([
          {..._json('1'), 'status': 'paused'},
        ]),
        200,
      ),
    );

    // F10: the detail (and the log) names the field: an unknown status.
    expect(
      repo.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          startsWith('watchlist.status:'),
        ),
      ),
    );
  });

  test('404 on getById → NotFoundException', () {
    final repo = _repo((_) async => http.Response('"Not found"', 404));

    expect(repo.getById('999999'), throwsA(isA<NotFoundException>()));
  });
}
