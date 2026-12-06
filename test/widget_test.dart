import 'package:flutter_test/flutter_test.dart';
import 'package:watch_next_f/features/shows/fake_shows_repository.dart';
import 'package:watch_next_f/features/watchlist/fake_watchlist_repository.dart';
import 'package:watch_next_f/main.dart';

void main() {
  testWidgets('the app starts on the fakes and opens Shows', (tester) async {
    await tester.pumpWidget(
      WatchNextApp(
        shows: FakeShowsRepository(),
        watchlist: FakeWatchlistRepository(),
      ),
    );

    expect(find.text('Shows'), findsOneWidget);
  });
}
