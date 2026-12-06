import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:watch_next_f/features/shows/fake_shows_repository.dart';
import 'package:watch_next_f/features/shows/shows_model.dart';
import 'package:watch_next_f/features/shows/shows_screen.dart';

Widget _app(ShowsModel model) => ChangeNotifierProvider.value(
  value: model,
  child: const MaterialApp(home: ShowsScreen()),
);

void main() {
  testWidgets('a list below 600 px, a grid from 600 px', (tester) async {
    final model = ShowsModel(FakeShowsRepository());
    // runAsync: the fake's Future.delayed needs the real clock.
    await tester.runAsync(() => model.search('e')); // all three fake shows
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(model));
    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(GridView), findsNothing);

    tester.view.physicalSize = const Size(800, 800);
    await tester.pump();
    expect(find.byType(GridView), findsOneWidget);
  });
}
