import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:watch_next_f/features/shows/fake_shows_repository.dart';
import 'package:watch_next_f/features/shows/show_detail_screen.dart';
import 'package:watch_next_f/features/watchlist/fake_watchlist_repository.dart';
import 'package:watch_next_f/features/watchlist/watchlist_model.dart';

void main() {
  testWidgets('Add to watchlist, then the button is disabled (no twice)', (
    tester,
  ) async {
    final model = WatchlistModel(FakeWatchlistRepository());
    // runAsync: the fakes' Future.delayed needs the real clock.
    final show = await tester.runAsync(() async {
      await model.load();
      return FakeShowsRepository().getById(82); // not in the fake watchlist
    });
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: MaterialApp(home: ShowDetailScreen(show: show!)),
      ),
    );
    expect(find.text('Game of Thrones'), findsWidgets); // title + heading
    expect(find.text('HBO · United States'), findsOneWidget); // nested twice

    await tester.tap(find.text('Add to watchlist'));
    await tester.pumpAndSettle();

    expect(model.contains(82), isTrue);
    expect(find.text('In your watchlist'), findsOneWidget);
    expect(find.text('Add to watchlist'), findsNothing);
  });

  // F5: the screen composes the catalogue show with the user's own entry.
  testWidgets('a show in the watchlist shows "Your progress" from both sides', (
    tester,
  ) async {
    final model = WatchlistModel(FakeWatchlistRepository());
    final (inList, notInList) = await tester.runAsync(() async {
      await model.load();
      final shows = FakeShowsRepository();
      return (await shows.getById(169), await shows.getById(82));
    }) as (dynamic, dynamic);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: MaterialApp(home: ShowDetailScreen(show: inList)),
      ),
    );
    // Breaking Bad: S5 E16 of 62 episodes, completed, and the show has ended.
    expect(
      find.text('Your progress: S5 · E16 · completed · 26 %'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: MaterialApp(home: ShowDetailScreen(show: notInList)),
      ),
    );
    expect(find.textContaining('Your progress'), findsNothing);

    // Added as "planned" while the catalogue says it has ended.
    await tester.tap(find.text('Add to watchlist'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Your progress: S1 · E0 · planned'), findsOne);
    expect(find.text('Ended: every episode is out'), findsOneWidget);
  });

  // F6: poster above the text below 600 px, beside it from 600 px.
  testWidgets('one column below 600 px, a row from 600 px', (tester) async {
    final model = WatchlistModel(FakeWatchlistRepository());
    final show = await tester.runAsync(() => FakeShowsRepository().getById(82));
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: MaterialApp(home: ShowDetailScreen(show: show!)),
      ),
    );
    final row = find.descendant(
      of: find.byType(ShowDetailScreen),
      matching: find.byWidgetPredicate(
        (w) => w is Row && w.crossAxisAlignment == CrossAxisAlignment.start,
      ),
    );
    expect(row, findsNothing);

    tester.view.physicalSize = const Size(800, 800);
    await tester.pump();
    expect(row, findsOneWidget);
  });
}
