import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watch_next_f/features/settings/settings_model.dart';

void main() {
  // R20, R32: what was saved is there at the next start.
  test('reads saved values and saves new ones', () async {
    SharedPreferences.setMockInitialValues({'darkMode': true});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsModel(prefs);
    expect(settings.dark, isTrue);
    expect(settings.hideEnded, isFalse);

    await settings.setDark(false);
    await settings.setHideEnded(true);
    await settings.setAvatar('avatar.jpg');

    final restarted = SettingsModel(prefs);
    expect(restarted.dark, isFalse);
    expect(restarted.hideEnded, isTrue);
    expect(restarted.avatarFile, 'avatar.jpg');
  });

  // R41: the developer host is saved; an empty field goes back to Env.
  test('saves the developer host, empty clears it', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsModel(prefs);
    expect(settings.devHost, isNull);

    await settings.setDevHost(' my.mockapi.io ');
    expect(SettingsModel(prefs).devHost, 'my.mockapi.io');

    await settings.setDevHost('');
    expect(SettingsModel(prefs).devHost, isNull);
  });
}
