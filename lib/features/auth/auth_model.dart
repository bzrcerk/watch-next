import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

// R29: fake login (SPEC §8): no server, any email + 8 characters works.
// Created in: main.dart, with signedIn = "a token is stored".
// Used by: LoginScreen (login), SettingsScreen (logout).
// Uses: SecureStore, the only place the token lives.
class AuthModel extends ChangeNotifier {
  // Called as AuthModel(store, signedIn: ...). `this._signedIn` in {} is a
  // private named parameter: the caller writes `signedIn:`, the field stays
  // private (only login / logout change it).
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
    // Any unique text works as a fake token: "tok_" + a hex hash.
    final hash = Object.hash(email, DateTime.now()).toUnsigned(32);
    final token = 'tok_${hash.toRadixString(16)}';
    await _store.writeToken(token);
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
