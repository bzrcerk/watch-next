import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/env.dart';
import 'core/routes.dart';
import 'features/shows/fake_shows_repository.dart';
import 'features/shows/shows_model.dart';
import 'features/shows/shows_repository.dart';
import 'features/watchlist/fake_watchlist_repository.dart';
import 'features/watchlist/watchlist_model.dart';
import 'features/watchlist/watchlist_repository.dart';

// Composition root (R19): the only place that picks fakes or real repositories.
void main() {
  // ponytail: HttpShowsRepository / HttpWatchlistRepository arrive in phase 3;
  // until then the real mode also runs on the fakes.
  final ShowsRepository shows = Env.useFakes
      ? FakeShowsRepository()
      : FakeShowsRepository();
  final WatchlistRepository watchlist = Env.useFakes
      ? FakeWatchlistRepository()
      : FakeWatchlistRepository();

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
        ChangeNotifierProvider(create: (_) => WatchlistModel(watchlist)),
      ],
      child: MaterialApp(
        title: 'WatchNext',
        theme: ThemeData(colorSchemeSeed: Colors.indigo),
        initialRoute: Routes.shows,
        // Phase 2 replaces these placeholders with the real screens.
        routes: {
          Routes.shows: (_) => _placeholder('Shows'),
          Routes.watchlist: (_) => _placeholder('Watchlist'),
        },
      ),
    );
  }
}

// ponytail: a function, not a class (one class per file, R34); deleted in phase 2.
Widget _placeholder(String title) => Scaffold(
  appBar: AppBar(title: Text(title)),
  body: Center(child: Text('$title — coming in phase 2')),
);
