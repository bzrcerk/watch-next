import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

// R29: fake login (SPEC §8). The token lives only in SecureStore; main.dart
// reads it before runApp to pick the first screen.
class AuthModel extends ChangeNotifier {
  // Callers still write `signedIn:` (private named parameter).
  AuthModel(
    this._store, {
    required this._signedIn,
    this.delay = const Duration(seconds: 1),
  });

  final SecureStore _store;
  final Duration delay;
  bool _signedIn;

  bool get signedIn => _signedIn;

  // False when the credentials are refused (password under 8 characters).
  Future<bool> login(String email, String password) async {
    await Future<void>.delayed(delay);
    if (password.length < 8) return false;
    final hash = Object.hash(email, DateTime.now()).toUnsigned(32);
    await _store.writeToken('tok_${hash.toRadixString(16)}');
    _signedIn = true;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    await _store.deleteToken();
    _signedIn = false;
    notifyListeners();
  }
}
