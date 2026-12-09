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
import 'features/episodes/episodes_model.dart';
import 'features/episodes/episodes_repository.dart';
import 'features/episodes/episodes_screen.dart';
import 'features/episodes/fake_episodes_repository.dart';
import 'features/episodes/http_episodes_repository.dart';
import 'features/auth/login_screen.dart';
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
  final auth = AuthModel(store, signedIn: signedIn);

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
    // F3: a 401 from either host signs the user out (→ /login).
    final tvmaze = ApiClient(
      http.Client(),
      host: Env.showsHost,
      store: store,
      onUnauthorized: auth.logout,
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
        onUnauthorized: auth.logout,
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

// Puts the models above every screen (provider) and builds MaterialApp.
// The tests build it too, with fakes (test/main_test.dart).
// Stateful only for the auth listener: signed out (Settings or a 401) →
// /login with no way back (R29, F3).
class WatchNextApp extends StatefulWidget {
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
  State<WatchNextApp> createState() => _WatchNextAppState();
}

class _WatchNextAppState extends State<WatchNextApp> {
  // The listener has no BuildContext under MaterialApp, so it navigates
  // through this key.
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    widget.auth.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    widget.auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    if (widget.auth.signedIn) return;
    unawaited(
      _navigator.currentState?.pushNamedAndRemoveUntil(
        Routes.login,
        (_) => false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // One ChangeNotifier per feature (R17); every screen below can
      // watch / read / select them.
      providers: [
        ChangeNotifierProvider.value(value: widget.auth),
        ChangeNotifierProvider.value(value: widget.settings),
        ChangeNotifierProvider(create: (_) => ShowsModel(widget.shows)),
        // Loaded at start: the show detail needs `contains` before the
        // Watchlist tab is ever opened.
        ChangeNotifierProvider(
          create: (_) => WatchlistModel(widget.watchlist)..load(),
        ),
      ],
      // Builder: a context below the providers, so the theme can watch
      // SettingsModel and switch the moment the user flips dark mode.
      child: Builder(
        builder: (context) {
          final dark = context.watch<SettingsModel>().dark;
          return MaterialApp(
            navigatorKey: _navigator,
            title: 'WatchNext',
            theme: ThemeData(colorSchemeSeed: Colors.indigo),
            darkTheme: ThemeData(
              colorSchemeSeed: Colors.indigo,
              brightness: Brightness.dark,
            ),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            initialRoute: widget.auth.signedIn ? Routes.shows : Routes.login,
            routes: _routes(),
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
          create: (_) =>
              EpisodesModel(widget.episodes, showId: show.id)..load(),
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
