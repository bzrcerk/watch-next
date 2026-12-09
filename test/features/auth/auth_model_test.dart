import 'package:flutter_test/flutter_test.dart';
import 'package:watch_next_f/core/storage/secure_store.dart';
import 'package:watch_next_f/features/auth/auth_model.dart';
import 'package:watch_next_f/features/auth/fake_auth_repository.dart';

class _MemoryStore implements SecureStore {
  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String token) async => this.token = token;

  @override
  Future<void> deleteToken() async => token = null;
}

void main() {
  test('login stores a tok_ token; logout deletes it', () async {
    final store = _MemoryStore();
    final auth = AuthModel(
      FakeAuthRepository(delay: Duration.zero),
      store,
      signedIn: false,
    );

    expect(await auth.login('a@b.kz', '12345678'), isTrue);
    expect(auth.signedIn, isTrue);
    expect(store.token, startsWith('tok_'));

    await auth.logout();
    expect(auth.signedIn, isFalse);
    expect(store.token, isNull);
  });

  test('a password under 8 characters is refused, nothing stored', () async {
    final store = _MemoryStore();
    final auth = AuthModel(
      FakeAuthRepository(delay: Duration.zero),
      store,
      signedIn: false,
    );

    expect(await auth.login('a@b.kz', '1234567'), isFalse);
    expect(auth.signedIn, isFalse);
    expect(store.token, isNull);
  });
}
