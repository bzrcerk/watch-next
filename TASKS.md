# TASKS.md — WatchNext (Lab 2 + Final project)

Who builds what, in which order. Names, endpoints and models are in `SPEC.md`; owners are in `TEAM.md`.
Tick a box only when its PR is **merged** (after the partner's review, R2). Each line ends with its requirement numbers.

**Rule from the handout:** build against the **fakes first**. After phase 1 the app runs with `--dart-define=USE_FAKES=true`, and it must keep running that way to the end (the defence machine has no network).

---

## Phase 0 — Set-up (day 1, together, ~2 h)

- [x] Create the GitHub repo (one per pair); both are collaborators; protect `main` (no direct pushes) — **Nikita** · R2
- [x] `flutter create watch_next`; add `flutter_lints`, `unawaited_futures`, `avoid_print` to `analysis_options.yaml` — **Nikita** · R37
- [x] Create the MockAPI project and the `watchlist` resource with the `WatchEntry` fields; put the base URL into `TEAM.md` — **Amina** · R8
- [x] Postman: TVMaze search + detail + a 404 → `docs/` — **Nikita**
- [x] Postman: MockAPI list / create (201) / update / delete → `docs/` — **Amina**
- [x] Fill `TEAM.md` (names, emails, split, workflow) and commit it — **both** · R1
- [x] Agree on the contracts in `TEAM.md` §3 and merge the empty signatures — **both**

## Phase 1 — Foundations + fakes (days 2–4)

**Nikita**
- [x] `ApiException` (sealed, 6 subclasses) — R6
- [x] `ApiClient`: `Uri.https`, `kRequestTimeout`, `_send` / `_check` / `_decode`, Bearer header, debug-only `log(name: 'api')` with method, path, status, time — R5, R9, R11
- [x] `tool/check_layers.sh` — R10
- [x] Shared views: `LoadingView`, `ErrorView`, `EmptyView`, `StaleBanner` — R21
- [x] `Show` + `ShowImage`, `Network`, `Country`, `Schedule` with `fromJson` / `toJson` / `copyWith`; `plainSummary`, `yearsLabel`, `isRunning` — R13–R16
- [x] `ShowsRepository` interface + `FakeShowsRepository(fail:, delay:)` — R7
- [x] `ShowsModel` — R17
- [x] Tests 1, 2, 3, 4 (SPEC §10) — R35

**Amina**
- [x] `SecureStore` (**first, same day**: A's `ApiClient` needs it) — R29
- [x] `WatchStatus` enum + `WatchEntry` with `fromJson` / `toJson` / `copyWith`; `progress`, `isFinished` — R13–R16
- [x] `WatchlistRepository` interface + `FakeWatchlistRepository(fail:, delay:)` (create / update / delete work in memory) — R7
- [x] `WatchlistModel` with `sorted` and `contains` — R17
- [x] `routes.dart` + `main.dart` composition root with `Env.useFakes` — R19, R28
- [x] Tests 9, 10, 11, 12, 13 — R35, R36

✅ Checkpoint: `flutter run --dart-define=USE_FAKES=true` opens; `flutter test` is green; `check_layers.sh` prints nothing.

## Phase 2 — Screens on fakes (days 5–7)

**Nikita**
- [x] Shows list: search with debounce, four states, `RefreshIndicator`, exhaustive error switch — R21, R22
- [x] Grid at ≥ 600 px via `LayoutBuilder` — R27
- [x] Show detail: nested data, `launchUrl` (bool checked), "Add to watchlist" with `select` + comment, TVMaze credit — R18, R27
- [x] Leaving the list mid-search keeps the console clean — R12
- [x] Test 8 (widget: shows error + Retry) — R35

**Amina**
- [x] Watchlist screen: four states, delete with `showDialog<bool>`, tap → form — R21, R23
- [x] Entry form: all fields, dropdown, two date pickers, validators, keyboard, `PopScope`, `pop(saved)` — R24, R25
- [x] Save button disabled + small spinner in flight; double tap = one request — R26
- [x] `NavigationBar`: Shows · Watchlist · Settings — R28
- [x] Test 15 (widget: watchlist error + Retry) — R35

✅ Checkpoint: the whole app works with fakes; you can add a show from the detail screen and see it in the watchlist.

## Phase 3 — Real APIs + storage (days 8–10)

**Nikita**
- [x] `HttpShowsRepository`: search unwraps `{score, show}`; detail; bad JSON → `BadResponseException('shows.<field>: …')` — R7, R15
- [x] `ShowsCache` in Documents; return the cache with `fromCache: true` on `NoConnectionException`; with no cache, the honest offline view — R30
- [x] `SettingsModel` (dark, hide ended) + settings screen; read before `runApp` — R20, R32
- [x] Tests 5, 6, 7 (`MockClient` 404 / 500 / SocketException) — R35

**Amina**
- [x] `HttpWatchlistRepository`: getAll / getById / create (201) / update / delete — R8, R15
- [x] `AuthModel` + login screen; first screen depends on the token; sign out clears it — R26, R28, R29
- [x] Test 14 (`MockClient` create / delete) — R35

✅ Checkpoint: real data on the emulator and on a phone; airplane mode shows the cached search with the banner.

## Phase 4 — Device + polish (days 11–12)

**Nikita**
- [x] `env.dart` (`SHOWS_HOST`, `WATCHLIST_HOST`, `ENV`, `USE_FAKES`), `env/local.json`, `env/prod.json` — **Amina**, done early in phase 1 (#11) — R41
- [x] About screen: version (build), mode, env, hosts, licences, TVMaze credit — R41
- [x] Developer host field only behind `kDebugMode` — R41
- [x] `docs/packages.md`: one verdict per package (from pub.dev) — R33

**Amina**
- [x] Profile photo: `image_picker` + `permission_handler`, all statuses, own dialog → `openAppSettings()`, Cancel handled, survives a restart — R31, R32
- [x] Manifest + Info.plist: only the permissions used, iOS usage strings, `<queries>` — R42
- [x] `docs/trace.md`: plant a crash, annotate message / first own frame with column / path — R38

**Both**
- [x] No `build()` over 60 lines; one class per file; `test/` mirrors `lib/` — R34
- [x] `flutter analyze` 0 · `dart format .` clean · both outputs pasted in README — R37

## Phase 5 — Release (days 13–14)

**Nikita** (v1.0.0)
- [x] `applicationId = kz.aminik.watchnext` (was `kz.<name>.watchnext`); sdk / version from `flutter.*` — R39
- [x] `.gitignore` first, then the keystore (outside the repo) + `key.properties`; release signed; `keytool -printcert` → `docs/` — R40
- [x] Build `--release --split-per-abi --obfuscate --split-debug-info`; archive the symbols; GitHub Release **v1.0.0** with the arm64 APK — R43, R44
- [x] `CHANGELOG.md` entry v1.0.0 — R4

**Amina** (v1.0.1)
- [x] Own icon (adaptive) + splash (Android 12) + display name "WatchNext" — R42
- [x] Bump to `1.0.1+2`; build; GitHub Release **v1.0.1** — R39, R43, R44
- [x] `CHANGELOG.md` entry v1.0.1 — R4

**Both**
- [x] Install the APK from the file on a real phone over mobile data; check login, search, offline, add, edit, delete, photo, About — R43
- [x] Fourteen-box checklist in README (from the lecture), every box with proof — R44
- [x] README: what it is, two screenshots, run lines incl. `USE_FAKES`, architecture in five lines, test count, team table, "Decisions" (8–12 sentences, owner after each) — R45

## Phase 6 — Defence prep (last 2–3 days)

- [x] `git shortlog -sn` → `TEAM.md`; both ≥ 35 % — R3
- [ ] Each person explains the partner's whole area to them (the defence asks about both)
- [ ] Each person does every pool task from **SPEC §11** in their own area on a throw-away branch: offline, `USE_FAKES=true`, no AI, 10-minute timer
- [ ] Pool 14 + 15 together: one of you plants a defect (`catch (e) {}`, `as double` on an int, `read` in `build`, a missing `mounted`, a Future in `build`, Temporary for user data), the other finds it from the symptom and writes the red test first
- [ ] Pool 16 together: bump the patch, build with `env/prod.json`, show the new version in About on the phone

---

## Phase 7 — Final project: what is missing in the code now

The final brief (`Final_Project_Brief.docx`) keeps R1–R45 and adds F1–F18. Checked against the code on 2026-12-08: only the gaps are listed. Already done and not repeated here: 4 states and Retry on both lists, debounced search through the API, offline cache + banner, grid at 600 px on Shows, empty watchlist with "Go to Shows", auth gate + its widget test, sign-out, 73 tests, no `!` in `lib/`, About with version / mode / env / host.

**Deadlines:** week 12 `PROPOSAL.md` approved · week 15 milestone **v1.0.0** · exam session **v1.1.0+**.

**Third feature: Episodes (`lib/features/episodes/`, owner Nikita) · F1**
- [x] `Episode` with `fromJson` / `toJson` / `copyWith`; `code` ("S01E05", "S01 Special"), `plainSummary`, `infoLine`; empty `airdate` → `null` — R13–R16
- [x] `EpisodesRepository` interface + `FakeEpisodesRepository(fail:, delay:)` + `HttpEpisodesRepository` (`GET /shows/{id}/episodes`, bad JSON → `BadResponseException('episodes: …')`) — R7, R15
- [x] `EpisodesModel` (one per opened screen, created in the route, `load()` in `create`) — R12, R17
- [x] `EpisodesScreen` (`/shows/episodes`): four states through the shared views, `RefreshIndicator`; "Episodes" button on the show detail — R21
- [x] `main.dart`: fake / real repository, one TVMaze `ApiClient` shared with the shows — R19
- [x] Tests: `episode_test` (4), `episodes_model_test` (3), `http_episodes_repository_test` (3), `episodes_screen_test` (3, incl. error + Retry) — R35, F12
- [x] Postman screenshot of `GET /shows/169/episodes` in `docs/`; check the fields against `Episode.fromJson` — **Nikita**
- [x] SPEC §7 / §9 / §10, `docs/map.md`, `PROPOSAL.md`: add the Episodes feature and the eighth screen — **Nikita**
- [x] PR `feature/episodes`, reviewed by Amina — R2

**Code**
- [x] 401 → login. `ApiClient.onUnauthorized` = `AuthModel.logout`; `WatchNextApp` listens to `AuthModel` and opens `/login`. Tests in `api_client_test` and `main_test` — **Amina** (written with Claude, she reviews) · F3, F10
- [x] 404 → "gone, go back". New text in `errorMessage`; `WatchlistModel` drops the entry; the form pops. Tests in `watchlist_model_test` and `entry_form_screen_test` — **Amina** (written with Claude, she reviews) · F10
- [x] Bad response → `log()` with the field. Done in `ShowsModel`, `EpisodesModel`, `WatchlistModel` (debug only) — **Nikita** · F10
- [x] Second screen that changes layout at 600 px. Show detail: poster beside the text from 600 px, with a test — **Nikita** · F6
- [x] Join of both resources in a model, with a test. `WatchlistModel.entryFor(showId)` + `WatchProgressLine` on the detail, tests in both features. `entryFor` is in Amina's file: she reviews it, and it goes into `TEAM.md` §2 as a contract — **Nikita** · F5
- [x] Check every screen at the largest system font and fix overflows (checked at 200 % on a 360 dp phone in a throw-away widget test: no overflow) — **both** · F6

**Docs and repo**
- [ ] `PROPOSAL.md` (skeleton with the facts is written; you write the sentence and the risks, then get it approved): user + sentence, features + owners, seven screens + states, data, storage + device, split, two risks — **both** · F1, F2
- [x] `docs/decisions.md` (table header exists; the decisions are yours): 10–15 one-line decisions, owner + rejected alternative — **both** · F14
- [x] Postman screenshots of TVMaze in `docs/` — **Nikita**
- [x] `CHANGELOG.md`: v1.0.0 (date at the release) + Unreleased (v1.1.0); a v1.0.1 entry goes in at the bump — **Amina** · R4, F15
- [x] `docs/release/about_v1.1.0_screenshot.jpg`, from the release APK on the phone — **Nikita** · F17
- [x] README: one-sentence pitch, **four** screenshots (done, five), build line, link to `docs/decisions.md`, 2-minute screen recording (`docs/release/screen_recording_v1.1.0.mp4`) — **Nikita** · F18
- [x] Full MockAPI base URL in `TEAM.md` — **Amina** · F8

**Release**
- [x] The release build itself works: `--release --split-per-abi --obfuscate --split-debug-info` with `env/prod.json`, built on 2026-12-08 (arm64 APK 18.6 MB). Still signed with the **debug** key and `com.example.watch_next_f`: the keystore and applicationId tasks in phase 5 are still open — **Nikita**
- [x] GitHub Release **v1.1.0** (version bumped, arm64 APK, symbols archived), fourteen boxes ticked for it — **both** · F15, F16

**Not to build in `main`:** final pool 3, 4, 6, 7, 8, 9 (derived value + select, filter/sort, empty state by reason, cache age, Duplicate/Share, survive leaving the screen); they are defence tasks.

---

### Balance check

| | Nikita | Amina |
|---|---|---|
| Feature | Shows: search, cache, grid, detail | Watchlist: full CRUD, form |
| Core | `core/api`, shared views | secure storage, routes, `main.dart`, env |
| Device / settings | settings, About | auth, profile photo, permissions |
| Release | signing, v1.0.0 | icon, splash, v1.0.1 |
| Tests | 1–8 | 9–15 |
| Docs | `packages.md`, Postman TVMaze | `trace.md`, Postman MockAPI |
