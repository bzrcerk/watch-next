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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const store = SecureStore();
  final signedIn = await store.readToken() != null;
  final settings = SettingsModel(await SharedPreferences.getInstance());
  final auth = AuthModel(FakeAuthRepository(), store, signedIn: signedIn);
  void onUnauthorized() => unawaited(auth.logout());

  final ShowsRepository shows;
  final EpisodesRepository episodes;
  final WatchlistRepository watchlist;
  if (Env.useFakes) {
    shows = FakeShowsRepository();
    episodes = FakeEpisodesRepository();
    watchlist = FakeWatchlistRepository();
  } else {
    final tvmaze = ApiClient(
      http.Client(),
      host: Env.showsHost,
      store: store,
      onUnauthorized: onUnauthorized,
    );
    shows = HttpShowsRepository(tvmaze, const ShowsCache());
    episodes = HttpEpisodesRepository(tvmaze);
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

final _navigatorKey = GlobalKey<NavigatorState>();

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
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => ShowsModel(shows)),
        ChangeNotifierProvider(
          create: (_) => WatchlistModel(watchlist)..load(),
        ),
      ],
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

  Map<String, WidgetBuilder> _routes() {
    return {
      Routes.login: (_) => const LoginScreen(),
      Routes.shows: (_) => const HomeScreen(),
      Routes.showDetail: (context) {
        final show = ModalRoute.settingsOf(context)?.arguments as Show;
        return ShowDetailScreen(show: show);
      },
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
