import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watch_next_f/core/api/api_client.dart';
import 'package:watch_next_f/core/storage/secure_store.dart';
import 'package:watch_next_f/features/auth/auth_model.dart';
import 'package:watch_next_f/features/auth/fake_auth_repository.dart';
import 'package:watch_next_f/features/episodes/fake_episodes_repository.dart';
import 'package:watch_next_f/features/settings/settings_model.dart';
import 'package:watch_next_f/features/shows/fake_shows_repository.dart';
import 'package:watch_next_f/features/watchlist/fake_watchlist_repository.dart';
import 'package:watch_next_f/features/watchlist/http_watchlist_repository.dart';
import 'package:watch_next_f/main.dart';

class _MemoryStore implements SecureStore {
  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String token) async => this.token = token;

  @override
  Future<void> deleteToken() async => token = null;
}

const _delay = Duration(milliseconds: 100);

late SharedPreferences _prefs;

Widget _app(_MemoryStore store, {required bool signedIn}) => WatchNextApp(
  shows: FakeShowsRepository(),
  episodes: FakeEpisodesRepository(),
  watchlist: FakeWatchlistRepository(),
  auth: AuthModel(FakeAuthRepository(delay: _delay), store, signedIn: signedIn),
  settings: SettingsModel(_prefs),
);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({}); // in memory, no disk
    _prefs = await SharedPreferences.getInstance();
  });

  testWidgets('signed in: starts on Shows; the NavigationBar switches tabs', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_MemoryStore(), signedIn: true));
    expect(find.text('Search for a series'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.bookmark_border));
    await tester.pumpAndSettle(); // the fake watchlist loads
    expect(find.text('Breaking Bad'), findsOneWidget);
    expect(find.text('Search for a series'), findsNothing);
  });

  testWidgets('no token: login with a spinner → Shows; sign out → login', (
    tester,
  ) async {
    final store = _MemoryStore();
    await tester.pumpWidget(_app(store, signedIn: false));
    expect(find.text('Sign in'), findsNWidgets(2)); // title + button

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'a@b.kz',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      '12345678',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(_delay);
    await tester.pumpAndSettle();
    expect(find.text('Search for a series'), findsOneWidget);
    expect(store.token, startsWith('tok_'));

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    // F7: Cancel keeps the user signed in.
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.token, startsWith('tok_'));

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    expect(store.token, isNull);
  });

  // F3: the real chain: MockAPI answers 401 → ApiClient.onUnauthorized →
  // AuthModel.logout → AuthRedirect opens login.
  testWidgets('a 401 from the API signs out and opens login', (tester) async {
    final store = _MemoryStore()..token = 'tok_expired';
    final auth = AuthModel(
      FakeAuthRepository(delay: _delay),
      store,
      signedIn: true,
    );
    final api = ApiClient(
      MockClient((_) async => http.Response('', 401)),
      host: 'example.com',
      store: store,
      onUnauthorized: () => unawaited(auth.logout()),
    );
    await tester.pumpWidget(
      WatchNextApp(
        shows: FakeShowsRepository(),
        episodes: FakeEpisodesRepository(),
        watchlist: HttpWatchlistRepository(api), // loads at start → 401
        auth: auth,
        settings: SettingsModel(_prefs),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    expect(store.token, isNull);
    expect(auth.signedIn, isFalse);
  });

  // F6: the largest system font (2×) on a phone and on a tablet, through the
  // three tabs with data on screen.
  for (final size in const [Size(400, 800), Size(900, 800)]) {
    testWidgets('F6: 2× font, ${size.width.toInt()} px wide: no overflow', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(_app(_MemoryStore(), signedIn: true));

      await tester.enterText(find.byType(TextField), 'a'); // all fake shows
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      expect(find.text('Breaking Bad'), findsOneWidget);
      expect(tester.takeException(), isNull);
      // Nothing is cut off: each show's last line stays inside its tile.
      for (final tile in find.byType(ListTile).evaluate()) {
        final box = tester.getRect(find.byWidget(tile.widget));
        final texts = find.descendant(
          of: find.byWidget(tile.widget),
          matching: find.byType(Text),
        );
        for (final text in texts.evaluate()) {
          expect(
            tester.getRect(find.byWidget(text.widget)).bottom,
            lessThanOrEqualTo(box.bottom),
          );
        }
      }

      await tester.tap(find.byIcon(Icons.bookmark_border));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
