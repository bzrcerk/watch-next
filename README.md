# WatchNext

WatchNext is a TV-series tracker for people who watch several shows at once and lose track of where they stopped. You search the public TVMaze catalogue, open a show with its episodes, and add it to your watchlist with a status, season, episode, rating and dates. The watchlist lives on our own CRUD backend (MockAPI.io), and the catalogue keeps working offline from the last search.

## Screenshots

From a real phone, release build **v1.0.0** (About: `1.0.0 (1)`, mode release, env local).

| Shows | Show detail | Watchlist | Entry form | About |
|---|---|---|---|---|
| <img src="docs/release/shows_screen_screenshot.jpg" width="160" alt="Shows"> | <img src="docs/release/detail_screen_screenshot.jpg" width="160" alt="Show detail"> | <img src="docs/release/watchlist_screen_screenshot.jpg" width="160" alt="Watchlist"> | <img src="docs/release/entry_group_screenshot.jpg" width="160" alt="Entry form"> | <img src="docs/release/about_screen_screenshot.jpg" width="160" alt="About"> |

## Run

Flutter 3.50.2 (stable) or newer: `material_ui` needs ≥ 3.47.

```sh
flutter pub get

# Offline, no network: both repositories are fakes (the defence mode, R19)
flutter run --dart-define=USE_FAKES=true

# Real APIs: TVMaze + MockAPI
flutter run --dart-define-from-file=env/local.json

# Same hosts, ENV=prod (shown in About)
flutter run --dart-define-from-file=env/prod.json
```

Login is fake: any email with `@` and a password of 8+ characters.

## Build

A signed release needs `android/key.properties` and the keystore (both outside git). Symbols are archived per version (F16):

```sh
flutter build apk --release --split-per-abi --obfuscate   --split-debug-info=build/symbols/<version>   --dart-define-from-file=env/prod.json
# → build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (goes to the GitHub Release)
```

## Architecture

1. `main.dart` is the only composition root: it reads `Env` and the stored token before `runApp`, then picks fake or HTTP repositories; `AuthRedirect` sends any sign-out (including a 401) to login.
2. `core/api`: one `ApiClient` (`Uri.https`, 10 s timeout, Bearer token, status checked before decoding) and a sealed `ApiException`.
3. `features/<name>` (shows, watchlist, auth, settings), one owner each: model with `fromJson` / `toJson`, a repository interface with a fake (plus an HTTP implementation for the two APIs), one `ChangeNotifier`, screens and tests.
4. Screens read state through `provider` and switch exhaustively on `ApiException` via `errorMessage`; the shared views live in `core/widgets`.
5. `tool/check_layers.sh` keeps `package:http` out of screens and Material out of models and repositories.

## Tests

89 tests, all offline (`MockClient`, fakes, mocked platform channels).

```
$ flutter test
00:10 +89: All tests passed!
```

## Code quality (R37)

```
$ flutter analyze
Analyzing watch_next_f...
No issues found! (ran in 1.7s)

$ dart format --output=none --set-exit-if-changed .
Formatted 76 files (0 changed) in 0.18 seconds.

$ bash tool/check_layers.sh
(no output, exit 0)
```

## Team

| Name | GitHub | Area |
|---|---|---|
| **Nikita** | [@bzrcerk](https://github.com/bzrcerk) | shows (catalogue), episodes, core/api, settings, release v1.0.0 |
| **Amina** | [@llifwx](https://github.com/llifwx) | watchlist (collection), auth, storage, env, release v1.1.0 |

Owners, contracts and workflow: [`TEAM.md`](TEAM.md). Plan: [`TASKS.md`](TASKS.md).

## Decisions

Every decision with its owner and the alternative we rejected: [`docs/documentation/decisions.md`](docs/documentation/decisions.md) (F14).

State lives in `provider`: one `ChangeNotifier` per feature, read with `watch` / `select` in screens and `read` in callbacks — Amina.
Every screen turns an `ApiException` into text through one exhaustive `errorMessage` in `core/api`, so a new subclass breaks the build until each screen handles it — Amina.
`ApiClient` checks the status before decoding and maps every failure to a sealed `ApiException` subclass, so no screen sees raw `http` errors — Nikita.
A 401 from either API calls `ApiClient.onUnauthorized`, which signs out and lets `AuthRedirect` open login — Amina.
The last shows search is cached as a file in Documents and returned with `fromCache: true` when there is no connection, so the catalogue works offline with a stale banner — Nikita.
Dark mode and "hide ended" live in `shared_preferences` and are read before `runApp`, so the first frame already has the right theme — Nikita.
A deleted watchlist entry leaves the list only after the server confirms; on failure it stays and a SnackBar explains — Amina.
`create` never sends an `id` because MockAPI generates it, and `create` / `update` return the server's entry so the form can `pop(savedEntry)` — Amina.
The show detail joins the catalogue show with the user's watchlist entry in `WatchedShow`, a model with its own test — Amina.
Lists switch to a grid from 600 px, and the width is divided by the system font scale so the largest font still gets a readable list — Amina.
The profile photo is saved as `Documents/avatar.jpg`, so it survives a restart without storing image bytes in preferences — Amina.
We stayed on Flutter 3.50.2 and raised AGP to 9.1.1 and `compileSdk` to 37 for `permission_handler` instead of downgrading packages — Amina.

## Pre-release checklist

From lecture 14, slide 25, for **v1.1.0** (R44, F16). A box is ticked only with its proof; the last three need the phone.

**Identity and version**
- [x] applicationId is final, reverse-domain: `kz.aminik.watchnext` (`android/app/build.gradle.kts`)
- [x] version: name bumped if users should notice; +N bumped always: `1.0.0+1` → `1.0.1+2` → `1.1.0+3` (`pubspec.yaml`, `CHANGELOG.md`)
- [x] app name and icon are ours: `android:label="WatchNext"`, `flutter_launcher_icons` from `assets/icon/icon.png`
- [x] splash configured for Android 12+: `flutter_native_splash` → `android_12` in `pubspec.yaml`

**Code and config**
- [x] `flutter analyze`: 0 issues; `dart format`: 0 changed; `flutter test`: 89 passed
- [x] no `print()` in `lib/`; every `log()` is under `kDebugMode`
- [x] no secrets in code or repo: `key.properties` and `*.jks` in `android/.gitignore`, `.env` in `.gitignore`; `env/*.json` hold only public hosts and are committed on purpose
- [x] permissions: only what we use (`INTERNET`, `CAMERA`); iOS `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` written
- [x] https only (`Uri.https` in `ApiClient`); timeout on every request (`kRequestTimeout`, 10 s, in `ApiClient`)

**Build and test**
- [x] release build with the production define: `--dart-define-from-file=env/prod.json`
- [x] `--obfuscate` + `--split-debug-info`; symbols archived with the build: `watchnext-v1.1.0-symbols.tar.gz` on the [v1.1.0 release](https://github.com/bzrcerk/watch-next/releases/tag/v1.1.0); signer in `docs/documentation/keytool_printcert.txt`
- [x] installed from the APK on a real phone, on mobile data
- [x] first launch, offline launch, a denied permission, rotate
- [x] About screen shows the right version and host: [`docs/release/about_v1.1.0_screenshot.jpg`](docs/release/about_v1.1.0_screenshot.jpg) from the v1.1.0 APK on the phone: `1.1.0 (2003)` (build 3 + 2000 for arm64 from `--split-per-abi`), release, env prod, both hosts

## Releases

- [v1.0.0](https://github.com/bzrcerk/watch-next/releases/tag/v1.0.0): first signed release, arm64 APK and symbols (Nikita).
- [v1.0.1](https://github.com/bzrcerk/watch-next/releases/tag/v1.0.1): patch, Kotlin Gradle plugin 2.4.20 (Amina).
- [v1.1.0](https://github.com/bzrcerk/watch-next/releases/tag/v1.1.0): "Watched up to here" on the Episodes screen (Amina).

## Real-phone test

v1.1.0 APK installed from the file, on mobile data (R43, R44). Phone: Samsung Galaxy S24+, Android 17.

| Check | Result |
|---|---|
| Login | OK |
| Search | OK |
| Offline launch (cache + banner) | OK |
| Add entry | OK |
| Edit entry | OK |
| Delete entry | OK |
| Profile photo (incl. a denied permission) | OK |
| Rotate | OK |
| About | `1.1.0 (2003)`, release, env prod ([screenshot](docs/release/about_v1.1.0_screenshot.jpg)) |

Screen recording of the main flow (F18): [`docs/release/screen_recording_v1.1.0.mp4`](docs/release/screen_recording_v1.1.0.mp4).
