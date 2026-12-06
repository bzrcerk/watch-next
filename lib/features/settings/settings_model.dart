import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// R17, R20, R32: settings kept in shared_preferences.
// Created in: main.dart, from prefs loaded before runApp, so the first frame
// already has the right theme (no flash).
// Used by: WatchNextApp (dark → theme), ShowsScreen (hideEnded),
// SettingsScreen (the switches, the avatar name).
// The token never goes here: it lives in SecureStore (R29).
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs)
    : _dark = _prefs.getBool(_darkKey) ?? false,
      _hideEnded = _prefs.getBool(_hideEndedKey) ?? false,
      _avatarFile = _prefs.getString(_avatarKey);

  static const _darkKey = 'darkMode';
  static const _hideEndedKey = 'hideEnded';
  static const _avatarKey = 'avatarFile';

  final SharedPreferences _prefs;

  bool _dark;
  bool _hideEnded;
  String? _avatarFile;

  bool get dark => _dark;
  bool get hideEnded => _hideEnded;
  String? get avatarFile => _avatarFile;

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();
    await _prefs.setBool(_darkKey, value);
  }

  Future<void> setHideEnded(bool value) async {
    _hideEnded = value;
    notifyListeners();
    await _prefs.setBool(_hideEndedKey, value);
  }

  // The file itself is in Documents (ProfilePhoto); only its name is kept here.
  Future<void> setAvatar(String fileName) async {
    _avatarFile = fileName;
    notifyListeners();
    await _prefs.setString(_avatarKey, fileName);
  }
}
