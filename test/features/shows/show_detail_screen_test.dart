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

  // F5: the WatchEntry for this show (fake watchlist: Breaking Bad, 16 of 62).
  testWidgets('a show in the watchlist shows its progress', (tester) async {
    final model = WatchlistModel(FakeWatchlistRepository());
    final show = await tester.runAsync(() async {
      await model.load();
      return FakeShowsRepository().getById(169);
    });
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: MaterialApp(home: ShowDetailScreen(show: show!)),
      ),
    );

    expect(find.text('S5 · E16 · completed · 26%'), findsOneWidget);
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
