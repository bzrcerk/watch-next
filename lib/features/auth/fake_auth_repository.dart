import 'auth_repository.dart';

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
    final hash = Object.hash(email, DateTime.now()).toUnsigned(32);
    return 'tok_${hash.toRadixString(16)}';
  }
}
