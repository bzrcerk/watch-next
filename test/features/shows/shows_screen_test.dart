import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watch_next_f/features/settings/settings_model.dart';
import 'package:watch_next_f/features/shows/fake_shows_repository.dart';
import 'package:watch_next_f/features/shows/shows_model.dart';
import 'package:watch_next_f/features/shows/shows_screen.dart';

late SettingsModel _settings;

Widget _app(ShowsModel model) => MultiProvider(
  providers: [
    ChangeNotifierProvider.value(value: model),
    ChangeNotifierProvider.value(value: _settings),
  ],
  child: const MaterialApp(home: ShowsScreen()),
);

const _delay = Duration(milliseconds: 100);

// The model lives inside the tree, so pumping another widget disposes it.
Widget _ownedApp() => MultiProvider(
  providers: [
    ChangeNotifierProvider(
      create: (_) => ShowsModel(FakeShowsRepository(delay: _delay)),
    ),
    ChangeNotifierProvider.value(value: _settings),
  ],
  child: const MaterialApp(home: ShowsScreen()),
);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({}); // in memory, no disk
    _settings = SettingsModel(await SharedPreferences.getInstance());
  });

  // Test 8
  testWidgets('error → Retry → spinner', (tester) async {
    final model = ShowsModel(FakeShowsRepository(fail: true, delay: _delay));
    await tester.pumpWidget(_app(model));

    final searching = model.search('breaking');
    await tester.pump(_delay);
    await searching;
    await tester.pump();
    expect(find.text('No connection'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(_delay); // let the retry finish
  });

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

  // R12: the test fails on a pending Timer or on an exception in the console.
  testWidgets('leaving during the debounce sends nothing', (tester) async {
    await tester.pumpWidget(_ownedApp());
    await tester.enterText(find.byType(TextField), 'bad');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('leaving mid-search leaves the console clean', (tester) async {
    await tester.pumpWidget(_ownedApp());
    await tester.enterText(find.byType(TextField), 'bad');
    await tester.pump(kSearchDebounce); // the request is now in flight
    await tester.pumpWidget(const SizedBox());
    await tester.pump(_delay); // the answer arrives after the screen is gone
  });
}
