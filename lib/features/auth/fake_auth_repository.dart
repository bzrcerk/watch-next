import 'auth_repository.dart';

// SPEC §8: any email, a password of 8+ characters, after 1 s, gets a token
// "tok_<hash>". `refuse: true` refuses every login (the error message test).
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    this.delay = const Duration(seconds: 1),
    this.refuse = false,
  });

  final Duration delay;
  final bool refuse;

  @override
  Future<String?> login(String email, String password) async {
    await Future<void>.delayed(delay);
    if (refuse || password.length < 8) return null;
    // Any unique text works as a fake token: "tok_" + a hex hash.
    final hash = Object.hash(email, DateTime.now()).toUnsigned(32);
    return 'tok_${hash.toRadixString(16)}';
  }
}
