# WatchNext

TODO (Amina + Nikita): two or three sentences in your own words on what the app is. Facts to build on: a TV-series tracker; search series in the public TVMaze catalogue, open one, add it to your watchlist and track status, season, episode, rating and dates; the watchlist lives on our own CRUD backend (MockAPI.io).

## Screenshots

TODO (Amina + Nikita): four screenshots from a real phone, saved in `docs/` and linked here (F18), and a two-minute screen recording of the main flow, in `docs/` or linked.

<!--
![Shows](docs/screenshot_shows.png)
![Show detail](docs/screenshot_show_detail.png)
![Watchlist](docs/screenshot_watchlist.png)
![Entry form](docs/screenshot_entry_form.png)
Recording: docs/main_flow.mp4 (or a link)
-->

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

83 tests, all offline (`MockClient`, fakes, mocked platform channels).

```
$ flutter test
00:06 +83: All tests passed!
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
| **Amina** | [@llifwx](https://github.com/llifwx) | watchlist (collection), auth, storage, env, release v1.0.1 |

Owners, contracts and workflow: [`TEAM.md`](TEAM.md). Plan: [`TASKS.md`](TASKS.md).

## Decisions

Every decision with its owner and the alternative we rejected: [`docs/decisions.md`](docs/decisions.md) (F14).

TODO (Amina + Nikita): 8–12 sentences in your own words, each ending with the owner's name (R45).

## Pre-release checklist

TODO (Amina + Nikita): paste the fourteen-box checklist from the lecture and tick each box with its proof (R44).

## Releases

TODO: links to the GitHub Releases **v1.0.0** (Nikita) and **v1.0.1** (Amina), and the real-phone test results (R43, R44).
