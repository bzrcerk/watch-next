import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:watch_next_f/core/api/api_client.dart';
import 'package:watch_next_f/core/api/api_exception.dart';
import 'package:watch_next_f/core/storage/secure_store.dart';
import 'package:watch_next_f/features/shows/http_shows_repository.dart';
import 'package:watch_next_f/features/shows/show.dart';
import 'package:watch_next_f/features/shows/shows_cache.dart';

class _NoToken implements SecureStore {
  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> writeToken(String token) async {}

  @override
  Future<void> deleteToken() async {}
}

// In memory: tests never touch the disk.
class _MemoryCache implements ShowsCache {
  String? query;
  List<Show>? items;

  @override
  Future<void> write(String query, List<Show> items) async {
    this.query = query;
    this.items = items;
  }

  @override
  Future<List<Show>?> read(String query) async =>
      query == this.query ? items : null;
}

HttpShowsRepository _repo(MockClientHandler handler, [ShowsCache? cache]) =>
    HttpShowsRepository(
      ApiClient(MockClient(handler), host: 'example.com', store: _NoToken()),
      cache ?? _MemoryCache(),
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

    final result = await repo.search('breaking');

    expect(sent.path, '/search/shows');
    expect(sent.queryParameters['q'], 'breaking');
    expect(result.items.single.id, 169);
    expect(result.fromCache, isFalse);
  });

  // R30
  test('offline → the saved search with fromCache: true', () async {
    final cache = _MemoryCache();
    var online = true;
    final repo = _repo((_) async {
      if (!online) throw const SocketException('offline');
      return http.Response(
        jsonEncode([
          {'score': 0.9, 'show': _show(169)},
        ]),
        200,
      );
    }, cache);
    await repo.search('breaking'); // saved

    online = false;
    final result = await repo.search('breaking');

    expect(result.fromCache, isTrue);
    expect(result.items.single.id, 169);
  });

  test('offline with nothing saved → NoConnectionException', () {
    final repo = _repo((_) => throw const SocketException('offline'));

    expect(repo.search('breaking'), throwsA(isA<NoConnectionException>()));
  });

  // F10: the detail (and the log) names the field that was wrong.
  test('a wrong type → BadResponseException naming shows.id', () {
    final repo = _repo((_) async => http.Response(jsonEncode(_show('x')), 200));

    expect(
      repo.getById(169),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          startsWith('shows.id:'),
        ),
      ),
    );
  });

  test('a wrong nested field names its whole path', () {
    final repo = _repo(
      (_) async => http.Response(
        jsonEncode({
          ..._show(169),
          'network': {
            'id': 20,
            'name': 'AMC',
            'country': {'name': 'United States', 'code': 1},
          },
        }),
        200,
      ),
    );

    expect(
      repo.getById(169),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          startsWith('shows.network.country.code:'),
        ),
      ),
    );
  });
}
