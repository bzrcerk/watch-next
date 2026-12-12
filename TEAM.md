# TEAM.md — WatchNext

> Split chosen: **by feature** (option 1 in the handout, section 4). Details: `SPEC.md`, plan: `TASKS.md`.

| Name | GitHub | Role |
|---|---|---|
| **Nikita** | [@bzrcerk](https://github.com/bzrcerk) | shows (catalogue), core/api, settings, release v1.0.0 |
| **Amina** | [@llifwx](https://github.com/llifwx) | watchlist (collection), auth, storage, release v1.1.0 |

**App:** WatchNext, a TV-series tracker
**Catalogue:** TVMaze (`https://api.tvmaze.com`), public, read-only, no key
**Collection backend:** MockAPI.io, resource `watchlist`, base URL: `https://6b152fb8aa93651fbc363556.mockapi.io/api/v1/watchlist`

---

## 1. Owners

| Area | Folder / files | Owner | Reviewer |
|---|---|---|---|
| Networking core | `lib/core/api/` (ApiClient, ApiException) | **Nikita** | Amina |
| Shared views | `lib/core/widgets/` | **Nikita** | Amina |
| Environment | `lib/core/env.dart`, `env/` | **Amina** | Nikita |
| **Shows (catalogue)** | `lib/features/shows/` | **Nikita** | Amina |
| **Episodes** | `lib/features/episodes/` | **Nikita** | Amina |
| Settings + About | `lib/features/settings/` | **Nikita** | Amina |
| Secure storage | `lib/core/storage/` | **Amina** | Nikita |
| Routes + composition root | `lib/core/routes.dart`, `lib/main.dart` | **Amina** | Nikita |
| **Watchlist (collection)** | `lib/features/watchlist/` (incl. the entry form) | **Amina** | Nikita |
| Auth + profile | `lib/features/auth/` (login, AuthRedirect, profile photo) | **Amina** | Nikita |
| Tests | `test/` mirrors `lib/`; each tests their own folders (SPEC §10) | Nikita + Amina | the other |
| Layer check | `tool/check_layers.sh` | **Nikita** | Amina |
| Release v1.0.0 | applicationId, signing, first build | **Nikita** | Amina |
| Release v1.1.0 | icon, splash, permissions, version bump | **Amina** | Nikita |
| Docs | `docs/packages.md` (Nikita), `docs/trace.md` (Amina), Postman (each their API) | Nikita + Amina | the other |

## 2. Contracts — agreed on day 1

| Contract | Written by | Used by |
|---|---|---|
| `SecureStore.readToken() → Future<String?>` | Amina | Nikita (`ApiClient`) |
| `ApiClient.get / post / put / delete` + the `ApiException` subclasses | Nikita | Amina (`HttpWatchlistRepository`, the watchlist screen's switch) |
| `LoadingView`, `ErrorView`, `EmptyView`, `StaleBanner` | Nikita | Amina (watchlist screen) |
| `WatchlistModel.create(WatchEntry)` and `contains(int showId)` | Amina | Nikita ("Add to watchlist" on the show detail) |
| `WatchlistModel.entryFor(int showId) → WatchEntry?` (F5, proposed by Nikita, to be reviewed) | Amina | Nikita (`WatchProgressLine` on the show detail) |
| How a `Show` becomes a new `WatchEntry` (`showId`, `showName`, `posterUrl`, status `planned`, `startedAt` = today) | Amina | Nikita |
| Route names in `routes.dart` | Amina | Nikita |
| `SettingsModel.dark` (theme in `main.dart`) | Nikita | Amina |

## 3. Workflow

- Branches: `feature/<short-name>` (e.g. `feature/shows-cache`, `feature/entry-form`).
- Every change reaches `main` through a pull request. **The other person reviews**, with at least one comment on every PR that changed something (R2).
- The **author merges** after approval. Nobody pushes to `main`.
- Commit messages name the change (`add offline cache for shows search`), never `fix`, `wip`, `final` (R3).
- Commit under your own GitHub account (name and email set in `git config`); small commits often, so `git shortlog -sn` stays ≥ 35 % each.

## 4. Contributions

Paste the output of `git shortlog -sn` here on the day of the defence.

```
   110	Amina
    64	Nikita
```

174 commits on 2026-12-12: Amina 63 %, Nikita 37 % (both ≥ 35 %). `.mailmap` joins Nikita's three git identities into one name. Run `git shortlog -sn` again on the day of the defence and replace this block.

## 5. Decisions

Five to ten one-line decisions, each with the name of who made it (R1). Write them when you make them; don't invent them at the end.

| # | Decision | Owner |
|---|---|---|
| 1 | `env.dart` moves from phase 4 to phase 1 and to Amina: `main.dart` needs `Env.useFakes` from the start (#11). | Amina + Nikita |
| 2 | State through `provider` (`ChangeNotifierProvider`, `context.select`), one `ChangeNotifier` per feature (#12). | Amina |
| 3 | All error texts come from one exhaustive `errorMessage(ApiException)` in `core/api`, shared by every screen (#16). | Amina |
| 4 | `WatchlistModel.create` / `update` return the server's entry (`null` when nothing was sent), so the form can `pop(savedEntry)` (#16). | Amina |
| 5 | A deleted entry leaves the list only after the server confirmed; on failure it stays and a SnackBar explains (#15). | Amina |
| 6 | `HttpWatchlistRepository.create` never sends `id`: MockAPI generates it (#19). | Amina |
| 7 | The profile photo is `Documents/avatar.jpg`; the widget finds it itself and hands the name to `SettingsModel` (#25). | Amina |
| 8 | Stay on Flutter 3.50.2: AGP 9.1.1 (#24) and `compileSdk = 37` for `permission_handler` (#28) instead of downgrading. | Amina |

