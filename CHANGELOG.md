# Changelog

All notable changes to WatchNext. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Each released version matches a GitHub Release with the arm64 APK (R4, F15).

## [Unreleased] — planned as v1.1.0 (final project)

### Added
- Episodes: every episode of a show from TVMaze (`/shows/episodes`), four states, pull to refresh.
- Show detail: the user's watchlist progress for that show (season, episode, status, %).
- Show detail: poster beside the text from 600 px.

### Changed
- A 401 from any request signs the user out and opens the login screen.
- A 404 says the item is gone; the entry form goes back and the watchlist drops the entry.
- A bad server response is logged in debug with the field that failed.
- Sign out: the app (not the Settings screen) opens the login screen.

## [1.0.0] — TODO: date of the GitHub Release

### Added
- Shows: debounced search through TVMaze, grid from 600 px, detail with nested network and country, offline cache with a stale banner.
- Watchlist on MockAPI: create, edit, delete with confirmation; entry form with validators, date pickers and a discard dialog.
- Fake login with the token in secure storage; settings (dark mode, hide ended shows) read before start; profile photo from camera or gallery.
- About: version, build mode, environment and hosts; TVMaze credit.
- `--dart-define=USE_FAKES=true` runs the whole app with no network.
