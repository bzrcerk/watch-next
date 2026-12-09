import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:watch_next_f/core/api/api_client.dart';
import 'package:watch_next_f/core/api/api_exception.dart';
import 'package:watch_next_f/core/storage/secure_store.dart';
import 'package:watch_next_f/features/episodes/http_episodes_repository.dart';

class _NoToken implements SecureStore {
  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> writeToken(String token) async {}

  @override
  Future<void> deleteToken() async {}
}

HttpEpisodesRepository _repo(MockClientHandler handler) =>
    HttpEpisodesRepository(
      ApiClient(MockClient(handler), host: 'example.com', store: _NoToken()),
    );

Map<String, Object?> _episode(Object? season) => {
  'id': 1,
  'name': 'Pilot',
  'season': season,
  'number': 1,
  'airdate': '2008-01-20',
};

void main() {
  test('getByShow asks /shows/{id}/episodes and parses the list', () async {
    late Uri sent;
    final repo = _repo((request) async {
      sent = request.url;
      return http.Response(jsonEncode([_episode(1)]), 200);
    });

    final episodes = await repo.getByShow(169);

    expect(sent.path, '/shows/169/episodes');
    expect(episodes.single.code, 'S01E01');
  });

  test('a 404 → NotFoundException', () {
    final repo = _repo((_) async => http.Response('', 404));

    expect(repo.getByShow(999), throwsA(isA<NotFoundException>()));
  });

  test('a wrong type → BadResponseException naming episodes', () {
    final repo = _repo(
      (_) async => http.Response(jsonEncode([_episode('1')]), 200),
    );

    expect(
      repo.getByShow(169),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          startsWith('episodes:'),
        ),
      ),
    );
  });
}
