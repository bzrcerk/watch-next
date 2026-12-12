# Changelog

All notable changes to WatchNext. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow `version:` in `pubspec.yaml` (F15).

## [Unreleased]

## [1.1.0] - 2026-12-12

Exam-session release.

### Added
- Episodes: "Watched up to here" on every numbered episode of a show in the watchlist; it moves the watchlist entry to that episode (a planned show becomes watching), and episodes up to the saved progress are ticked.

## [1.0.1] - 2026-12-11

Patch release: the app is the same as 1.0.0; the version is bumped (R39) and the build is updated.

### Added
- Postman screenshots of TVMaze (search, show detail, 404, episodes) in `docs/`.

### Fixed
- Kotlin Gradle plugin 2.4.0 → 2.4.20: the release build no longer warns that Flutter support for the Kotlin version will be dropped.

## [1.0.0] - 2026-12-09

Week 15 milestone. Release APK signed with the team key, application id `kz.aminik.watchnext`.

### Added
- Shows: search TVMaze as you type (400 ms debounce), a grid from 600 px, the show detail with network, schedule and the official site, an offline cache with a stale banner.
- Watchlist on MockAPI: list with four states, add from a show, edit in a form with validators and date pickers, delete after a confirm; a grid from 600 px.
- "Your progress" on the show detail, joining the catalogue show with the watchlist entry.
- Episodes: every episode of a show from TVMaze (`/shows/episodes`), four states, pull to refresh.
- Show detail: poster beside the text from 600 px.
- Fake login with the token in secure storage; a 401 from either API signs out and opens login.
- Settings (dark mode, hide ended shows), About (version, mode, environment, hosts), a profile photo from the camera or the gallery.
- Offline mode with `--dart-define=USE_FAKES=true`.
- Own icon, Android 12 splash and the name "WatchNext".

### Fixed
- Grid cards no longer cut their text with the largest system font.

<!--
At each release: rename [Unreleased] to the version and the date, bump
`version:` in pubspec.yaml, and start a new empty [Unreleased].

## [1.1.0] - YYYY-MM-DD   (exam session, full scope)
-->
