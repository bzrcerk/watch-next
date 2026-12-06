import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:watch_next_f/features/watchlist/fake_watchlist_repository.dart';
import 'package:watch_next_f/features/watchlist/watchlist_model.dart';
import 'package:watch_next_f/features/watchlist/watchlist_screen.dart';

const _delay = Duration(milliseconds: 100);

Widget _app(WatchlistModel model) => ChangeNotifierProvider.value(
  value: model,
  child: MaterialApp(home: WatchlistScreen(onGoToShows: () {})),
);

void main() {
  // Test 15
  testWidgets('error → Retry → spinner', (tester) async {
    final model = WatchlistModel(
      FakeWatchlistRepository(fail: true, delay: _delay),
    );
    await tester.pumpWidget(_app(model));

    final loading = model.load();
    await tester.pump(_delay);
    await loading;
    await tester.pump();
    expect(find.text('No connection'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(_delay); // let the retry finish
  });

  testWidgets('swipe → confirm → the entry is removed', (tester) async {
    final model = WatchlistModel(FakeWatchlistRepository(delay: _delay));
    await tester.pumpWidget(_app(model));
    final loading = model.load();
    await tester.pump(_delay);
    await loading;
    await tester.pump();
    expect(find.text('Severance'), findsOneWidget);

    await tester.drag(find.text('Severance'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(find.text('Severance'), findsNothing);
    expect(model.contains(44458), isFalse);
  });

  testWidgets('delete button → confirm → the entry is removed', (tester) async {
    final model = WatchlistModel(FakeWatchlistRepository(delay: _delay));
    await tester.pumpWidget(_app(model));
    final loading = model.load();
    await tester.pump(_delay);
    await loading;
    await tester.pump();

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Severance'),
        matching: find.byTooltip('Remove'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();

    expect(find.text('Severance'), findsNothing);
    expect(model.contains(44458), isFalse);
  });
}
