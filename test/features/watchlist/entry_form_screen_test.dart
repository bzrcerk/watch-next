import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:watch_next_f/features/watchlist/entry_form_screen.dart';
import 'package:watch_next_f/features/watchlist/fake_watchlist_repository.dart';
import 'package:watch_next_f/features/watchlist/watch_entry.dart';
import 'package:watch_next_f/features/watchlist/watchlist_model.dart';

const _delay = Duration(milliseconds: 100);

// A host page that opens the form and keeps what it popped with.
Future<WatchlistModel> _openForm(
  WidgetTester tester,
  void Function(WatchEntry?) onResult, {
  FakeWatchlistRepository? repository,
}) async {
  // Tall enough that the whole form is built without scrolling.
  await tester.binding.setSurfaceSize(const Size(800, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final model = WatchlistModel(
    repository ?? FakeWatchlistRepository(delay: _delay),
  );
  final loading = model.load();
  await tester.pump(_delay);
  await loading;
  final entry = model.items.firstWhere((e) => e.showName == 'Severance');
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: model,
      child: MaterialApp(
        // Scaffold: a snackbar shown just before the form pops lands here,
        // as it lands on WatchlistScreen in the app.
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => onResult(
                await Navigator.push<WatchEntry>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EntryFormScreen(entry: entry),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return model;
}

void main() {
  testWidgets('Save sends one update and pops with the saved entry', (
    tester,
  ) async {
    WatchEntry? result;
    final model = await _openForm(tester, (r) => result = r);

    await tester.enterText(find.widgetWithText(TextFormField, 'Episode'), '7');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(_delay);
    await tester.pumpAndSettle();

    expect(result?.episode, 7);
    expect(model.items.firstWhere((e) => e.id == result?.id).episode, 7);
    expect(find.text('Discard changes?'), findsNothing);
  });

  testWidgets('back on a dirty form asks; a clean form leaves at once', (
    tester,
  ) async {
    await _openForm(tester, (_) {});

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget); // clean: gone, no dialog

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Note'), 'x');
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('validators: episode above total, rating out of range', (
    tester,
  ) async {
    await _openForm(tester, (_) {});

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Total episodes'),
      '3',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Rating (1–10)'),
      '11',
    );
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('More than total episodes'), findsOneWidget);
    expect(find.text('At most 10'), findsOneWidget);
  });

  // F10: 404 on Save → "gone" message and the form goes back by itself.
  testWidgets('Save on an entry deleted on the server goes back', (
    tester,
  ) async {
    final repository = FakeWatchlistRepository(delay: _delay);
    WatchEntry? result;
    var popped = false;
    await _openForm(tester, (r) {
      result = r;
      popped = true;
    }, repository: repository);
    final deleting = repository.delete('2'); // Severance, deleted elsewhere
    await tester.pump(_delay);
    await deleting;

    await tester.enterText(find.widgetWithText(TextFormField, 'Episode'), '7');
    await tester.tap(find.text('Save'));
    await tester.pump(_delay);
    await tester.pumpAndSettle();

    expect(popped, isTrue);
    expect(result, isNull);
    expect(find.text('open'), findsOneWidget);
    expect(
      find.text('This is gone (deleted on the server). Go back.'),
      findsOneWidget,
    );
  });
}
