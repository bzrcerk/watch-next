import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/home_screen.dart';
import 'core/routes.dart';
import 'core/storage/secure_store.dart';
import 'features/shows/fake_shows_repository.dart';
import 'features/shows/shows_model.dart';
import 'features/shows/shows_repository.dart';
import 'features/watchlist/entry_form_screen.dart';
import 'features/watchlist/fake_watchlist_repository.dart';
import 'features/watchlist/http_watchlist_repository.dart';
import 'features/watchlist/watch_entry.dart';
import 'features/watchlist/watchlist_model.dart';
import 'features/watchlist/watchlist_repository.dart';

// Composition root (R19): the only place that picks fakes or real repositories.
void main() {
  // ponytail: HttpShowsRepository arrives with Nikita's phase 3; until then
  // the real mode runs Shows on the fake.
  final ShowsRepository shows = Env.useFakes
      ? FakeShowsRepository()
      : FakeShowsRepository();
  final WatchlistRepository watchlist = Env.useFakes
      ? FakeWatchlistRepository()
      : HttpWatchlistRepository(
          ApiClient(
            http.Client(),
            host: Env.watchlistHost,
            store: const SecureStore(),
          ),
        );

  runApp(WatchNextApp(shows: shows, watchlist: watchlist));
}

class WatchNextApp extends StatelessWidget {
  const WatchNextApp({super.key, required this.shows, required this.watchlist});

  final ShowsRepository shows;
  final WatchlistRepository watchlist;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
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
        initialRoute: Routes.shows,
        routes: {
          Routes.shows: (_) => const HomeScreen(),
          Routes.entryForm: (context) => EntryFormScreen(
            entry: ModalRoute.settingsOf(context)?.arguments as WatchEntry,
          ),
        },
      ),
    );
  }
}
