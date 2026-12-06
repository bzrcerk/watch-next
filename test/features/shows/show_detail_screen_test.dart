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
}
