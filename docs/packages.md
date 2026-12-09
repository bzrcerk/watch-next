# Packages (R33)

One sentence per package: why we use it and what we checked on its live pub.dev page (publisher, likes, pub points, last update, platforms). Versions are from `pubspec.lock`; pub.dev figures checked on 2026-12-09.

| Package | Version | Used for | Verdict (from pub.dev) |
|---|---|---|---|
| `http` | 1.6.0 | `ApiClient`, `MockClient` in tests | `dart.dev` (Dart team), 8483 likes, 160/160 points, last release 1.6.0 on 2025-11-10, all six platforms. Keep: official, and `MockClient` makes the repositories testable offline. |
| `provider` | 6.1.5+1 | `ChangeNotifierProvider`, `watch` / `read` / `select` | `dash-overflow.net` (Remi Rousselet), 11015 likes, 150/160 points, 6.1.5+1 on 2025-08-19, all platforms. Keep: the course's state tool; stable API, no release needed. |
| `flutter_secure_storage` | 10.3.4 | the token (`SecureStore`) | `steenbakker.dev`, 4515 likes, 160/160 points, latest 11.2.0 on 2026-09-16 (we are on 10.3.4), all platforms. Keep: Keychain / Keystore for the token; the major bump is not needed for one string. |
| `shared_preferences` | 2.5.6 | `SettingsModel` | `flutter.dev`, 10593 likes, 160/160 points, 2.5.6 on 2026-10-05, all platforms. Keep: official, right place for two flags and a file name. |
| `path_provider` | 2.1.6 | Documents: `ShowsCache`, `avatar.jpg` | `flutter.dev`, 5577 likes, 160/160 points, 2.1.6 on 2026-06-15, all platforms except web. Keep: official; web is not a target. |
| `url_launcher` | 6.3.3 | links on show detail and About | `flutter.dev`, 8196 likes, 160/160 points, 6.3.3 on 2026-10-02, all platforms. Keep: official; returns a `bool` we check. |
| `package_info_plus` | 10.2.2 | version and build number in About | `fluttercommunity.dev`, 2811 likes, 150/160 points, 10.2.2 on 2026-10-01, all platforms. Keep: the only way to read version + build at runtime without hard-coding. |
| `material_ui` | 1.12.0 | Material widgets import | `flutter.dev`, 326 likes, 140/160 points, latest 1.13.0 on 2026-12-07 (we are on 1.12.0), all platforms. Keep: official Material package; few likes because it is new, the publisher is what matters. |
| `image_picker` | 1.2.4 | profile photo | `flutter.dev`, 7779 likes, 160/160 points, 1.2.4 on 2026-10-06, all platforms. Keep: official camera / gallery picker. |
| `permission_handler` | 13.0.2 | camera permission flow | `baseflow.com`, 6018 likes, 160/160 points, latest 13.1.1 on 2026-12-07 (we are on 13.0.2), android / ios / windows / web. Keep: gives every status incl. permanently denied and `openAppSettings()`; needs `compileSdk 37`. |
| `cupertino_icons` | 1.0.9 | from `flutter create` | `flutter.dev`, 1012 likes, 160/160 points, latest 2.0.0 on 2026-09-29 (we are on 1.0.9). Not imported anywhere in `lib/`: left from `flutter create`, candidate for removal. |
| `flutter_lints` (dev) | 6.0.0 | `flutter analyze` rules | `flutter.dev`, 1344 likes, 160/160 points, 6.0.0 on 2025-05-27. Keep: official lint set, dev-only. |
| `flutter_launcher_icons` (dev) | 0.14.4 | adaptive icon | `fluttercommunity.dev`, 8051 likes, 150/160 points, 0.14.4 on 2025-06-10. Keep: dev-only, generates the adaptive icon once. |
| `flutter_native_splash` (dev) | 2.4.8 | Android 12 splash | `jonhanson.net`, 9824 likes, 160/160 points, 2.4.8 on 2026-05-29, android / ios / web. Keep: dev-only, generates the Android 12 splash. |
