import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';

// R29, F1, F3: signed in or not. The token comes from AuthRepository and
// lives only in SecureStore.
// Created in: main.dart, with signedIn = "a token is stored".
// Used by: LoginScreen (login), SettingsScreen (logout), AuthRedirect, and
// ApiClient.onUnauthorized (a 401 → logout).
class AuthModel extends ChangeNotifier {
  // Called as AuthModel(repository, store, signedIn: ...). `this._signedIn`
  // in {} is a private named parameter: the caller writes `signedIn:`, the
  // field stays private (only login / logout change it).
  AuthModel(this._repository, this._store, {required this._signedIn});

  final AuthRepository _repository;
  final SecureStore _store;
  bool _signedIn;

  bool get signedIn => _signedIn;

  // False when the credentials are refused.
  Future<bool> login(String email, String password) async {
    final token = await _repository.login(email, password);
    if (token == null) return false;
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
