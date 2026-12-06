import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:watch_next_f/core/api/api_client.dart';
import 'package:watch_next_f/core/api/api_exception.dart';
import 'package:watch_next_f/core/storage/secure_store.dart';
import 'package:watch_next_f/features/shows/http_shows_repository.dart';

class _NoToken implements SecureStore {
  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> writeToken(String token) async {}

  @override
  Future<void> deleteToken() async {}
}

HttpShowsRepository _repo(MockClientHandler handler) => HttpShowsRepository(
  ApiClient(MockClient(handler), host: 'example.com', store: _NoToken()),
);

// The fields Show.fromJson needs, in TVMaze's shape.
Map<String, Object?> _show(Object? id) => {
  'id': id,
  'name': 'Breaking Bad',
  'genres': ['Drama'],
  'schedule': {'time': '22:00', 'days': []},
  'url': 'https://www.tvmaze.com/shows/169/breaking-bad',
};

void main() {
  test('search sends ?q= and unwraps {score, show}', () async {
    late Uri sent;
    final repo = _repo((request) async {
      sent = request.url;
      return http.Response(
        jsonEncode([
          {'score': 0.9, 'show': _show(169)},
        ]),
        200,
      );
    });

    final shows = await repo.search('breaking');

    expect(sent.path, '/search/shows');
    expect(sent.queryParameters['q'], 'breaking');
    expect(shows.single.id, 169);
  });

  test('a wrong type → BadResponseException naming shows', () {
    final repo = _repo((_) async => http.Response(jsonEncode(_show('x')), 200));

    expect(
      repo.getById(169),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          startsWith('shows:'),
        ),
      ),
    );
  });
}
