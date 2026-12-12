import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._repository, this._store, {required this._signedIn});

  final AuthRepository _repository;
  final SecureStore _store;
  bool _signedIn;

  bool get signedIn => _signedIn;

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
