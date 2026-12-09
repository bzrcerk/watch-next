# Decisions (F14)

Ten to fifteen one-line decisions. Each names its owner and the alternative that was rejected. Written by us, in our own words.

| # | Decision | Owner | Rejected alternative |
|---|---|---|---|
| 1 | Errors are one sealed `ApiException` with six subclasses, thrown by `ApiClient` after it checks the status and before it decodes. | Nikita | Catching `http` / `SocketException` / `FormatException` in each repository and screen. |
| 2 | Every screen gets its error text from one exhaustive `errorMessage(ApiException)` in `core/api` (#16). | Amina | A message per screen, which drifts apart and misses new subclasses. |
| 3 | State lives in `provider`: one `ChangeNotifier` per feature, `watch` / `select` in `build`, `read` in callbacks (#12). | Amina | `setState` in screens, or `bloc` / `riverpod` (not in the course). |
| 4 | Every repository has an interface and a deterministic `Fake…`; `main.dart` picks fake or HTTP from `Env.useFakes`. | Amina + Nikita | Mocking only in tests: the app could not run offline on the defence machine. |
| 5 | `env.dart` moves to phase 1 and to Amina, because `main.dart` needs `Env.useFakes` from the start (#11). | Amina + Nikita | Leaving it in phase 4 and hard-coding hosts until then. |
| 6 | The last shows search is cached as a file in Documents and returned with `fromCache: true` on `NoConnectionException`. | Nikita | Caching in `shared_preferences` (not for large JSON) or in a temp folder the OS may clear. |
| 7 | Search is debounced and sent to TVMaze's own `?q=` query (F4). | Nikita | Fetching a whole list once and filtering it on the phone. |
| 8 | Dark mode and "hide ended" live in `shared_preferences` and are read before `runApp`. | Nikita | Reading them after the first frame, which flashes the wrong theme. |
| 9 | The token lives in `flutter_secure_storage`; a 401 from either API calls `ApiClient.onUnauthorized`, which signs out and `AuthRedirect` opens login. | Amina | Token in `shared_preferences` (plain text), and handling 401 separately in every screen. |
| 10 | A deleted entry leaves the list only after the server confirms; on failure it stays and a SnackBar explains (#15). | Amina | Optimistic delete that removes first and has to put the entry back on failure. |
| 11 | `create` never sends `id` (MockAPI generates it); `create` / `update` return the server's entry so the form can `pop(savedEntry)` (#16, #19). | Amina | Generating ids on the phone, and reloading the whole list after every save. |
| 12 | The show detail joins the catalogue show and the user's entry in `WatchedShow`, a model with a test (F5). | Amina | Looking the entry up inside the widget's `build`. |
| 13 | Lists become grids from 600 px, the width divided by the system font scale, through `LayoutBuilder` (F6). | Amina + Nikita | `MediaQuery` screen width alone, which breaks with the largest font. |
| 14 | The profile photo is saved as `Documents/avatar.jpg`; only its name goes to `SettingsModel` (#25). | Amina | Image bytes in `shared_preferences`, or the picker's temp path that disappears. |
| 15 | Stay on Flutter 3.50.2 and raise AGP to 9.1.1 and `compileSdk` to 37 for `permission_handler` (#24, #28). | Amina | Downgrading `permission_handler` and the Flutter SDK. |
