import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// R29: the token lives only here. ApiClient reads it (TEAM.md §2),
// AuthModel writes it on login and deletes it on sign out.
class SecureStore {
  const SecureStore([this._storage = const FlutterSecureStorage()]);

  static const _tokenKey = 'token';

  final FlutterSecureStorage _storage;

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> writeToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<void> deleteToken() => _storage.delete(key: _tokenKey);
}
