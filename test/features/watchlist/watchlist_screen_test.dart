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

  // F6: the layout follows the width the list really has.
  Future<void> pumpLoaded(
    WidgetTester tester, {
    required Size size,
    double textScale = 1,
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    // The system font size, as Settings → Display → Font size sets it.
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final model = WatchlistModel(FakeWatchlistRepository(delay: _delay));
    await tester.pumpWidget(_app(model));
    final loading = model.load();
    await tester.pump(_delay);
    await loading;
    await tester.pump();
  }

  testWidgets('F6: a list on a phone, a grid from 600 px', (tester) async {
    await pumpLoaded(tester, size: const Size(400, 800));
    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(GridView), findsNothing);

    await pumpLoaded(tester, size: const Size(900, 800));
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Breaking Bad'), findsOneWidget);
  });

  // A tile squeezed into a too-small cell throws nothing, its text is just
  // cut off: check that the last line really sits inside the tile.
  void expectNotCut(WidgetTester tester) {
    final subtitle = find.text('S5 · E16 · completed');
    final tile = find.ancestor(of: subtitle, matching: find.byType(ListTile));
    expect(
      tester.getRect(subtitle).bottom,
      lessThanOrEqualTo(tester.getRect(tile).bottom),
    );
  }

  testWidgets('F6: the largest system font (2×): a list, nothing cut off', (
    tester,
  ) async {
    await pumpLoaded(tester, size: const Size(400, 800), textScale: 2);
    final context = tester.element(find.text('Breaking Bad'));
    expect(MediaQuery.textScalerOf(context).scale(10), 20); // really 2×
    expectNotCut(tester);

    // 900 px at 2× counts as 450 px: still a list, so the text can wrap.
    await pumpLoaded(tester, size: const Size(900, 800), textScale: 2);
    expect(find.byType(GridView), findsNothing);
    expectNotCut(tester);
  });

  testWidgets('F6: 1.3× font on a tablet keeps the grid, nothing cut off', (
    tester,
  ) async {
    await pumpLoaded(tester, size: const Size(900, 800), textScale: 1.3);
    expect(find.byType(GridView), findsOneWidget);
    expectNotCut(tester);
  });
}
