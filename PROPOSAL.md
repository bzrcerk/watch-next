# PROPOSAL.md — WatchNext (Final project)

One page, approved by the instructor in the week-12 / week-13 practice. Once approved this is a contract: any scope change after week 13 is written in the "Changes" section at the bottom.

## The user and the sentence

TODO (Nikita + Amina): who uses it and what it does for them, in one sentence, in your own words.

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

TODO (Nikita + Amina): the two things most likely to go wrong and what you do then.

## Changes after approval

(none yet)
