import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:watch_next_f/features/episodes/episodes_model.dart';
import 'package:watch_next_f/features/episodes/episodes_screen.dart';
import 'package:watch_next_f/features/episodes/fake_episodes_repository.dart';
import 'package:watch_next_f/core/api/api_exception.dart';
import 'package:watch_next_f/features/watchlist/fake_watchlist_repository.dart';
import 'package:watch_next_f/features/watchlist/watch_entry.dart';
import 'package:watch_next_f/features/watchlist/watchlist_model.dart';

const _delay = Duration(milliseconds: 100);

// Show 169 is in the fake watchlist (Breaking Bad, S05E16); 1 is not.
Widget _app(
  FakeEpisodesRepository repository, {
  int showId = 169,
  WatchlistModel? watchlist,
}) => MultiProvider(
  providers: [
    ChangeNotifierProvider(
      create: (_) => watchlist ?? WatchlistModel(FakeWatchlistRepository()),
    ),
    ChangeNotifierProvider(
      create: (_) => EpisodesModel(repository, showId: showId)..load(),
    ),
  ],
  child: const MaterialApp(home: EpisodesScreen(showName: 'Breaking Bad')),
);

void main() {
  testWidgets('loading → the episodes', (tester) async {
    await tester.pumpWidget(_app(FakeEpisodesRepository(delay: _delay)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(_delay);
    expect(find.text('S01E01'), findsOneWidget);
    expect(find.text('Pilot'), findsOneWidget);
  });

  testWidgets('error → Retry → spinner', (tester) async {
    await tester.pumpWidget(
      _app(FakeEpisodesRepository(fail: true, delay: _delay)),
    );
    await tester.pump(_delay);
    expect(find.text('No connection'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(_delay); // let the retry finish
  });

  // R12: the test fails on an exception in the console.
  testWidgets('leaving mid-request leaves the console clean', (tester) async {
    await tester.pumpWidget(_app(FakeEpisodesRepository(delay: _delay)));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(_delay);
  });

  testWidgets('"Watched up to here" moves the progress', (tester) async {
    final watchlist = WatchlistModel(FakeWatchlistRepository());
    await tester.runAsync(watchlist.load);
    await tester.pumpWidget(
      _app(FakeEpisodesRepository(), watchlist: watchlist),
    );
    await tester.pump(Duration.zero); // the fakes answer
    await tester.pump(); // the list is drawn

    // S05E16 saved: the three numbered episodes are watched, the special
    // has no button.
    expect(find.byIcon(Icons.check_circle), findsNWidgets(3));
    expect(find.byTooltip('Watched up to here'), findsNWidgets(3));

    await tester.tap(find.byTooltip('Watched up to here').at(1)); // S01E02
    await tester.pump(Duration.zero); // the fake saves
    await tester.pump(); // the icons change

    expect(watchlist.entryFor(169)?.season, 1);
    expect(watchlist.entryFor(169)?.episode, 2);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
  });

  testWidgets('a show not in the watchlist has no buttons', (tester) async {
    await tester.pumpWidget(_app(FakeEpisodesRepository(), showId: 1));
    await tester.pump(Duration.zero);
    await tester.pump();
    expect(find.text('S01E01'), findsOneWidget);
    expect(find.byTooltip('Watched up to here'), findsNothing);
  });

  testWidgets('a failed save shows a SnackBar', (tester) async {
    final watchlist = WatchlistModel(_UpdateFails());
    await tester.runAsync(watchlist.load);
    await tester.pumpWidget(
      _app(FakeEpisodesRepository(), watchlist: watchlist),
    );
    await tester.pump(Duration.zero); // the fakes answer
    await tester.pump(); // the list is drawn

    await tester.tap(find.byTooltip('Watched up to here').first);
    await tester.pump(Duration.zero); // the save fails
    await tester.pump(); // the SnackBar appears

    expect(find.text('No connection'), findsOneWidget);
    expect(watchlist.entryFor(169)?.season, 5); // unchanged
  });
}

// Loads the two fake entries, then every save fails with no connection.
class _UpdateFails extends FakeWatchlistRepository {
  @override
  Future<WatchEntry> update(WatchEntry entry) async =>
      throw const NoConnectionException();
}
