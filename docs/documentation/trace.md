# Reading a stack trace (R38)

Owner: Amina. The crash below was planted on purpose, captured, and reverted; it is not in the code.

## 1. The planted defect

One of the defence-pool defects (`as double` on an int), in `WatchEntry.fromJson`:

```diff
// lib/features/watchlist/watch_entry.dart, line 33
-      rating: (json['rating'] as num?)?.toInt(),
+      rating: (json['rating'] as double?)?.toInt(),
```

MockAPI (and the test JSON) sends `"rating": 9`. In Dart, `9` decoded from JSON is an `int`, and an `int` is not a `double`, so the cast fails at run time. The analyzer cannot see it: `json['rating']` is `dynamic`.

## 2. The trace, exactly as printed

Command: `flutter test test/features/watchlist/watch_entry_test.dart --plain-name "round-trips"` (test 9).

```
00:00 +0 -1: fromJson parses MockAPI JSON and toJson round-trips [E]
  type 'int' is not a subtype of type 'double?' in type cast
  package:watch_next_f/features/watchlist/watch_entry.dart 33:31  new WatchEntry.fromJson
  test\features\watchlist\watch_entry_test.dart 30:30             main.<fn>
```

## 3. Annotated

| Part | Text | What it tells us |
|---|---|---|
| **Message** | `type 'int' is not a subtype of type 'double?' in type cast` | A `TypeError` from an `as` cast. Read it as "got **int**, the code asked for **double?**". The `?` only means null would have passed; a non-null value still has to be a `double`. |
| **First own frame** | `package:watch_next_f/features/watchlist/watch_entry.dart 33:31  new WatchEntry.fromJson` | The top frame is our own code, so the bug is here, not in a package. `new WatchEntry.fromJson` is the factory constructor that threw. |
| **Line : column** | `33:31` | Line 33 is the `rating:` line. Column 31 (counted from 1) lands on the `as` keyword of `json['rating'] as double?`: the exact expression that failed, not just the line. |
| **Path** | `package:watch_next_f/...` | `watch_next_f` is the package name from `pubspec.yaml`, and `package:watch_next_f/` maps to `lib/`. So the file is `lib/features/watchlist/watch_entry.dart`. |
| **Next frame** | `test\features\watchlist\watch_entry_test.dart 30:30  main.<fn>` | The caller: the anonymous test body (`main.<fn>`) at line 30, `WatchEntry.fromJson(_json())`. A plain relative path, because test files are not under `lib/`. In the running app this frame would be `HttpWatchlistRepository` instead. |

## 4. From the trace to the fix

1. The message names the two types: the JSON holds an `int`, the code casts to `double?`.
2. The first own frame gives file, line and column: `watch_entry.dart` 33:31, the `as double?`.
3. Fix: read numbers as `num` and convert (SPEC §4, R13): `(json['rating'] as num?)?.toInt()`. That accepts `9` and `9.0`.
4. Test 9 (`fromJson` with MockAPI JSON) is the red test that catches it; it is green again after the fix.

In the app the same error never reaches a screen as a red box: `HttpWatchlistRepository` turns a `TypeError` into `BadResponseException('watchlist: …')` (R15), and the Watchlist screen shows "Something went wrong" without Retry.

## 5. Release builds

A release APK is built with `--obfuscate --split-debug-info` (R43), so its frames show obfuscated names and no `file line:column`. To read such a trace, keep the symbols from that build and run `flutter symbolize -i <trace.txt> -d <symbols>/app.android-arm64.symbols`.
