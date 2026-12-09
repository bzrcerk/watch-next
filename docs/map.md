# Code map: where each feature lives

For the defence: "where is it, who calls it, where does it lead". Every file in
`lib/` also starts with a comment that says the same for that file.

## Layers (dependencies point down only)

```
screens / widgets          ShowsScreen, ShowDetailScreen, WatchlistScreen, EntryFormScreen, ...
   │ watch / read / select
models (ChangeNotifier)    ShowsModel, EpisodesModel, WatchlistModel, AuthModel, SettingsModel
   │ constructor
repositories (interface)   ShowsRepository, EpisodesRepository, WatchlistRepository
   │                       Http… (real) or Fake… (USE_FAKES=true), picked in main.dart
ApiClient / cache / store  ApiClient, ShowsCache, SecureStore, shared_preferences
   │
the world                  TVMaze, MockAPI, Documents folder, Keychain/Keystore
```

`lib/main.dart` builds everything, from the bottom up, and is the only file
that names an `Http…` class (R19).

## Start of the app

| Step | File |
|---|---|
| Read the token → first screen is login or shows | `main.dart` → `SecureStore.readToken` |
| Read settings before `runApp` (no theme flash) | `main.dart` → `SettingsModel(prefs)` |
| Fakes or real APIs | `main.dart`, `Env.useFakes` (`core/env.dart`) |
| Models above all screens | `WatchNextApp.build` (`MultiProvider`) |
| Route name → screen | `WatchNextApp._routes`, names in `core/routes.dart` |

## Shows (Nikita)

**Search.** Typing → wait 400 ms → TVMaze → list.

```
ShowsScreen._onChanged           (Timer, kSearchDebounce)       shows/shows_screen.dart
 → ShowsModel.search             (loading, error, items)        shows/shows_model.dart
 → ShowsRepository.search        (interface)                    shows/shows_repository.dart
 → HttpShowsRepository.search    (unwrap {score, show})         shows/http_shows_repository.dart
 → ApiClient.get('/search/shows', q)                            core/api/api_client.dart
 → Show.fromJson → Network.fromJson → Country.fromJson          shows/show.dart, network.dart, country.dart
```

- Four states: `ShowsScreen._body` → `LoadingView`, `ErrorView`, `EmptyView` (`core/widgets/`).
- Error text: `errorMessage` (`core/api/error_message.dart`).
- Grid at 600 px: `ShowsScreen._results` (`LayoutBuilder`, `kGridBreakpoint`).
- Pull to refresh / Retry: `ShowsModel.retry`.
- "Hide ended shows": `SettingsModel.hideEnded` → `ShowsModel.visibleItems`.
- Leaving mid-search (R12): `ShowsScreen.dispose` cancels the timer; `ShowsModel._isOutdated`.

**Offline (R30).**

```
ApiClient: SocketException / TimeoutException → NoConnectionException
 → HttpShowsRepository.search catches it → ShowsCache.read(query)
 → found: (items, fromCache: true) → ShowsModel.fromCache → StaleBanner
 → not found: rethrow → ErrorView "No connection" + Retry
```

Every good search is saved by `ShowsCache.write` to `Documents/shows_cache.json`.

**Detail.** Tap a show → `ShowsScreen._openDetail` → `Routes.showDetail` with the
`Show` as argument → `ShowDetailScreen`. Labels come from getters on `Show`
(`infoLine`, `networkLabel`, `scheduleLabel`, `plainSummary`, R16). Links:
`ShowDetailScreen._open` → `launchUrl`, `false` → SnackBar (R27).

**Add to watchlist (the bridge between the features).**

```
AddToWatchlistButton (select: contains, saving)     shows/widgets/add_to_watchlist_button.dart
 → _newEntry(): Show → WatchEntry (status planned, startedAt today)
 → WatchlistModel.create                            watchlist/watchlist_model.dart
 → HttpWatchlistRepository.create → ApiClient.post (201)
```

**Progress on the detail (F5, the join of both resources).**
`WatchProgressLine` (`shows/widgets/watch_progress_line.dart`) selects
`WatchlistModel.entryFor(show.id)` and shows season, episode, status and
progress of the user's `WatchEntry` for that TVMaze show.

**Wide detail (F6).** `ShowDetailScreen.build`: `LayoutBuilder`, below
`kGridBreakpoint` the poster is on top, from 600 px it is on the left.

## Episodes (Nikita)

```
ShowDetailScreen "Episodes"      (Routes.episodes, Show as argument)   shows/show_detail_screen.dart
 → main.dart route: EpisodesModel(episodes, showId)..load()            one model per opened screen
 → EpisodesRepository.getByShow   (interface)                          episodes/episodes_repository.dart
 → HttpEpisodesRepository         GET /shows/{id}/episodes             episodes/http_episodes_repository.dart
 → Episode.fromJson               ("" airdate → null)                  episodes/episode.dart
 → EpisodesScreen                 four states, RefreshIndicator        episodes/episodes_screen.dart
```

- Labels: `Episode.code` ("S01E05"), `infoLine`, `plainSummary` (R16).
- Leaving mid-request (R12): the route's provider disposes the model; `EpisodesModel._disposed`.

## Watchlist (Amina)

| Feature | Chain |
|---|---|
| List | `WatchlistScreen` → `WatchlistModel.load` (called in `main.dart`) → `HttpWatchlistRepository.getAll` → `ApiClient.get` |
| Sorted by name | `WatchlistModel.sorted` (a copy; `items` keeps the server order) |
| Edit | tap → `WatchlistScreen._edit` → `Routes.entryForm` → `EntryFormScreen._save` → `WatchlistModel.update` → `ApiClient.put` → `pop(saved)` |
| Delete | swipe or Remove → `WatchlistScreen._delete` → `_confirmDelete` (`showDialog<bool>`) → `WatchlistModel.delete` → `ApiClient.delete` |
| Double tap = one request | `WatchlistModel.create / update / delete`: `if (_saving) return` |
| Dirty form asks | `EntryFormScreen`: `PopScope(canPop: !_dirty)` → `_onPopBlocked` → `_confirmDiscard` |
| Validators | `EntryFormScreen._validateSeason / Episode / Total / Rating / Finished` |

## Auth, settings, photo

| Feature | Chain |
|---|---|
| Login | `LoginScreen._submit` → `AuthModel.login` → `SecureStore.writeToken` → `Routes.shows` |
| Token on requests | `ApiClient._send` → `SecureStore.readToken` → `Authorization: Bearer` (R9) |
| Sign out | `SettingsScreen._signOut` → `AuthModel.logout` → `SecureStore.deleteToken`; `WatchNextApp._onAuthChanged` (listener) → `Routes.login` |
| 401 (F3) | `ApiClient._send` → `onUnauthorized` (= `AuthModel.logout`, set in `main.dart`) → the same listener → `Routes.login` |
| 404 (F10) | `WatchlistModel.update / delete` → `_removeLocally`; `EntryFormScreen._save` pops; text from `errorMessage` |
| Dark mode | `SettingsScreen` switch → `SettingsModel.setDark` → prefs; `WatchNextApp` watches `dark` |
| Profile photo | `ProfilePhoto._choose` → `_cameraAllowed` (permission) → `_pickAndSave` → `Documents/avatar.jpg` → `SettingsModel.setAvatar` |

## Errors

`ApiClient._check` (status → exception) and `_decode` (bad JSON) throw the
`ApiException` subclasses from `core/api/api_exception.dart`. Repositories turn
a failed cast in `fromJson` into `BadResponseException` (`_parseSearch`,
`_parseEntry`, …). Models store the exception; screens show
`errorMessage(error)`. `ShowsModel` and `EpisodesModel` also `log()` the
`BadResponseException.detail` (which field) in debug (F10).

## Tests

`test/` mirrors `lib/`: the test for `lib/x/y.dart` is `test/x/y_test.dart`.
SPEC §10 tests 1–8: `show_test`, `shows_model_test`, `api_client_test`,
`shows_screen_test`. Tests 9–15: `watch_entry_test`, `watchlist_model_test`,
`http_watchlist_repository_test`, `watchlist_screen_test`. Episodes:
`test/features/episodes/` (model, notifier, `MockClient`, widget).
