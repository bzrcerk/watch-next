import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/home_screen.dart';
import 'core/routes.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/auth_redirect.dart';
import 'features/auth/fake_auth_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/episodes/episodes_model.dart';
import 'features/episodes/episodes_repository.dart';
import 'features/episodes/episodes_screen.dart';
import 'features/episodes/fake_episodes_repository.dart';
import 'features/episodes/http_episodes_repository.dart';
import 'features/settings/about_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/shows/fake_shows_repository.dart';
import 'features/shows/http_shows_repository.dart';
import 'features/shows/shows_cache.dart';
import 'features/shows/show.dart';
import 'features/shows/show_detail_screen.dart';
import 'features/shows/shows_model.dart';
import 'features/shows/shows_repository.dart';
import 'features/watchlist/entry_form_screen.dart';
import 'features/watchlist/fake_watchlist_repository.dart';
import 'features/watchlist/http_watchlist_repository.dart';
import 'features/watchlist/watch_entry.dart';
import 'features/watchlist/watchlist_model.dart';
import 'features/watchlist/watchlist_repository.dart';

// Composition root (R19): the only place that builds real objects and picks
// fakes (--dart-define=USE_FAKES=true) or the real network.
// What it builds: SecureStore → ApiClient (one per host) → repositories →
// models (ChangeNotifierProvider) → MaterialApp with the routes.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Storage, read before runApp.
  const store = SecureStore();
  // R28, R29: the first screen depends on the stored token.
  final signedIn = await store.readToken() != null;
  // R20: settings are read before runApp, so the first frame has the theme.
  final settings = SettingsModel(await SharedPreferences.getInstance());
  // The login is fake in both modes (SPEC §8), behind AuthRepository.
  final auth = AuthModel(FakeAuthRepository(), store, signedIn: signedIn);
  // F3: a 401 from either API signs out; AuthRedirect then opens login.
  void onUnauthorized() => unawaited(auth.logout());

  // 2. Repositories: fakes, or the real APIs.
  final ShowsRepository shows;
  final EpisodesRepository episodes;
  final WatchlistRepository watchlist;
  if (Env.useFakes) {
    shows = FakeShowsRepository();
    episodes = FakeEpisodesRepository();
    watchlist = FakeWatchlistRepository();
  } else {
    // Shows and episodes both come from TVMaze: one client for that host.
    final tvmaze = ApiClient(
      http.Client(),
      host: Env.showsHost,
      store: store,
      onUnauthorized: onUnauthorized,
    );
    shows = HttpShowsRepository(tvmaze, const ShowsCache());
    episodes = HttpEpisodesRepository(tvmaze);
    // R41: the developer host from Settings counts only in a debug build.
    final watchlistHost = kDebugMode
        ? settings.devHost ?? Env.watchlistHost
        : Env.watchlistHost;
    watchlist = HttpWatchlistRepository(
      ApiClient(
        http.Client(),
        host: watchlistHost,
        store: store,
        onUnauthorized: onUnauthorized,
      ),
    );
  }

  // 3. The app.
  runApp(
    WatchNextApp(
      shows: shows,
      episodes: episodes,
      watchlist: watchlist,
      auth: auth,
      settings: settings,
    ),
  );
}

// One navigator for the app; AuthRedirect uses it to open login (F3).
final _navigatorKey = GlobalKey<NavigatorState>();

// Puts the models above every screen (provider) and builds MaterialApp.
// The tests build it too, with fakes (test/main_test.dart).
class WatchNextApp extends StatelessWidget {
  const WatchNextApp({
    super.key,
    required this.shows,
    required this.episodes,
    required this.watchlist,
    required this.auth,
    required this.settings,
  });

  final ShowsRepository shows;
  final EpisodesRepository episodes;
  final WatchlistRepository watchlist;
  final AuthModel auth;
  final SettingsModel settings;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // One ChangeNotifier per feature (R17); every screen below can
      // watch / read / select them.
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => ShowsModel(shows)),
        // Loaded at start: the show detail needs `contains` before the
        // Watchlist tab is ever opened.
        ChangeNotifierProvider(
          create: (_) => WatchlistModel(watchlist)..load(),
        ),
      ],
      // Builder: a context below the providers, so the theme can watch
      // SettingsModel and switch the moment the user flips dark mode.
      child: Builder(
        builder: (context) {
          final dark = context.watch<SettingsModel>().dark;
          return AuthRedirect(
            navigatorKey: _navigatorKey,
            child: MaterialApp(
              navigatorKey: _navigatorKey,
              title: 'WatchNext',
              theme: ThemeData(colorSchemeSeed: Colors.indigo),
              darkTheme: ThemeData(
                colorSchemeSeed: Colors.indigo,
                brightness: Brightness.dark,
              ),
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              initialRoute: auth.signedIn ? Routes.shows : Routes.login,
              routes: _routes(),
            ),
          );
        },
      ),
    );
  }

  // R28: route name → screen. A screen that needs data gets it as the route
  // argument (Navigator.pushNamed(..., arguments: x)).
  Map<String, WidgetBuilder> _routes() {
    return {
      Routes.login: (_) => const LoginScreen(),
      Routes.shows: (_) => const HomeScreen(),
      Routes.showDetail: (context) {
        final show = ModalRoute.settingsOf(context)?.arguments as Show;
        return ShowDetailScreen(show: show);
      },
      // A new EpisodesModel per opened screen: provider disposes it when the
      // screen is left (R12).
      Routes.episodes: (context) {
        final show = ModalRoute.settingsOf(context)?.arguments as Show;
        return ChangeNotifierProvider(
          create: (_) => EpisodesModel(episodes, showId: show.id)..load(),
          child: EpisodesScreen(showName: show.name),
        );
      },
      Routes.about: (_) => const AboutScreen(),
      Routes.entryForm: (context) {
        final entry = ModalRoute.settingsOf(context)?.arguments as WatchEntry;
        return EntryFormScreen(entry: entry);
      },
    };
  }
}
