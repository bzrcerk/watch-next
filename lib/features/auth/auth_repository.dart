// F1, R7: AuthModel only knows this interface; main.dart picks the fake
// (the login is fake, SPEC §8). A real server would be one more class here.
abstract interface class AuthRepository {
  // A token when the credentials are accepted; null when they are refused.
  Future<String?> login(String email, String password);
}
