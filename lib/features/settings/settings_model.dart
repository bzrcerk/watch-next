import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs)
    : _dark = _prefs.getBool(_darkKey) ?? false,
      _hideEnded = _prefs.getBool(_hideEndedKey) ?? false,
      _avatarFile = _prefs.getString(_avatarKey),
      _devHost = _prefs.getString(_devHostKey);

  static const _darkKey = 'darkMode';
  static const _hideEndedKey = 'hideEnded';
  static const _avatarKey = 'avatarFile';
  static const _devHostKey = 'devHost';

  final SharedPreferences _prefs;

  bool _dark;
  bool _hideEnded;
  String? _avatarFile;
  String? _devHost;

  bool get dark => _dark;
  bool get hideEnded => _hideEnded;
  String? get avatarFile => _avatarFile;

  String? get devHost => _devHost;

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

  Future<void> setAvatar(String fileName) async {
    _avatarFile = fileName;
    notifyListeners();
    await _prefs.setString(_avatarKey, fileName);
  }

  Future<void> setDevHost(String value) async {
    final host = value.trim();
    _devHost = host.isEmpty ? null : host;
    notifyListeners();
    if (host.isEmpty) {
      await _prefs.remove(_devHostKey);
    } else {
      await _prefs.setString(_devHostKey, host);
    }
  }
}
