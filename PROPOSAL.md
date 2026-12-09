# PROPOSAL.md — WatchNext (Final project)

One page, approved by the instructor in the week-12 / week-13 practice. Once approved this is a contract: any scope change after week 13 is written in the "Changes" section at the bottom.

## The user and the sentence

"A student who follows several TV series at once finds a show in the TVMaze catalogue and keeps track of the season and episode they stopped at, even offline."

## Features (F1)

| Feature | Folder | Owner |
|---|---|---|
| Shows: search the TVMaze catalogue, detail, offline cache | `lib/features/shows/` | Nikita |
| Episodes: every episode of a show | `lib/features/episodes/` | Nikita |
| Watchlist: full CRUD of the user's entries | `lib/features/watchlist/` | Amina |
| Auth, settings, profile photo | `lib/features/auth/`, `lib/features/settings/` | Amina / Nikita |

## Screens (F2)

| Screen | What it shows | States |
|---|---|---|
| Login | email + password, fake login | form, in flight, refused |
| Shows | debounced search via the API, grid at 600 px | loading · error · empty · data · stale banner |
| Show detail | poster, nested network → country, schedule, rating, summary; the user's progress for this show; layout changes at 600 px | — (data from the route) |
| Episodes | every episode of the show | loading · error · empty · data |
| Watchlist | the user's entries | loading · error · empty · data |
| Entry form | create / edit an entry | clean · dirty · saving · validation errors |
| Settings | dark mode, hide ended, photo, sign out | — |
| About | version, mode, env, hosts, TVMaze credit | — |

## Data

- Catalogue: TVMaze `https://api.tvmaze.com` (public, read-only): `GET /search/shows?q=`, `GET /shows/{id}`, `GET /shows/{id}/episodes`.
- Collection: MockAPI.io resource `watchlist`, base URL in `TEAM.md`.
- `Show`: nested `Network → Country`, `Schedule`, `ShowImage`; nullable `network`, `image`, `officialSite`, `ended`, `rating`, `summary` (HTML).
- `WatchEntry(id: String, showId, showName, posterUrl?, status, season, episode, totalEpisodes?, rating?, startedAt, finishedAt?, note)`.
- `Episode(id, season, number?, name, airdate?, runtime?, rating?, imageUrl?, summary?)`.

## Storage and device

Token → secure storage · dark mode, hide ended, avatar name → `shared_preferences` · last search → Documents file · profile photo → camera / gallery behind `permission_handler`, saved in Documents.

## Split

See the owner table in `TEAM.md`. Demo: Nikita shows search, offline, detail, episodes, About; Amina shows login, watchlist CRUD, form, photo.

## Risks

1. **MockAPI is down, rate-limited or the free project is deleted** → the app runs end to end with `--dart-define=USE_FAKES=true` (F11), which is how it is demonstrated on the exam machine; the base URL is one value in `env/*.json`, so a new project or a local Mockoon takes one line.
2. **No network in the exam room** → the fakes cover every screen; on the phone the shows search falls back to the file cache with the stale banner and the watchlist says "No connection" with a Retry (F9).

## Changes after approval

- 2026-12-08: the instructor allowed WatchNext (our Lab 2 app) to be the final project instead of a new app; the scope above extends it with the episodes feature, the auth gate, the composed show detail and the second release.
