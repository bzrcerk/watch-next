import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:watch_next_f/features/episodes/episodes_model.dart';
import 'package:watch_next_f/features/episodes/episodes_screen.dart';
import 'package:watch_next_f/features/episodes/fake_episodes_repository.dart';

const _delay = Duration(milliseconds: 100);

Widget _app(FakeEpisodesRepository repository) => ChangeNotifierProvider(
  create: (_) => EpisodesModel(repository, showId: 169)..load(),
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
}
