import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/home_screen.dart';
import 'core/routes.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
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

// Composition root (R19): the only place that picks fakes or real repositories.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const store = SecureStore();
  // R28, R29: the first screen depends on the stored token.
  final signedIn = await store.readToken() != null;

  final ShowsRepository shows = Env.useFakes
      ? FakeShowsRepository()
      : HttpShowsRepository(
          ApiClient(http.Client(), host: Env.showsHost, store: store),
          const ShowsCache(),
        );
  final WatchlistRepository watchlist = Env.useFakes
      ? FakeWatchlistRepository()
      : HttpWatchlistRepository(
          ApiClient(http.Client(), host: Env.watchlistHost, store: store),
        );

  runApp(
    WatchNextApp(
      shows: shows,
      watchlist: watchlist,
      auth: AuthModel(store, signedIn: signedIn),
    ),
  );
}

class WatchNextApp extends StatelessWidget {
  const WatchNextApp({
    super.key,
    required this.shows,
    required this.watchlist,
    required this.auth,
  });

  final ShowsRepository shows;
  final WatchlistRepository watchlist;
  final AuthModel auth;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(create: (_) => ShowsModel(shows)),
        // Loaded at start: the show detail needs `contains` before the
        // Watchlist tab is ever opened.
        ChangeNotifierProvider(
          create: (_) => WatchlistModel(watchlist)..load(),
        ),
      ],
      child: MaterialApp(
        title: 'WatchNext',
        theme: ThemeData(colorSchemeSeed: Colors.indigo),
        initialRoute: auth.signedIn ? Routes.shows : Routes.login,
        routes: {
          Routes.login: (_) => const LoginScreen(),
          Routes.shows: (_) => const HomeScreen(),
          Routes.showDetail: (context) => ShowDetailScreen(
            show: ModalRoute.settingsOf(context)?.arguments as Show,
          ),
          Routes.entryForm: (context) => EntryFormScreen(
            entry: ModalRoute.settingsOf(context)?.arguments as WatchEntry,
          ),
        },
      ),
    );
  }
}
