import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watch_next_f/features/shows/fake_shows_repository.dart';
import 'package:watch_next_f/features/watchlist/fake_watchlist_repository.dart';
import 'package:watch_next_f/main.dart';

void main() {
  testWidgets('the app starts on Shows; the NavigationBar switches tabs', (
    tester,
  ) async {
    await tester.pumpWidget(
      WatchNextApp(
        shows: FakeShowsRepository(),
        watchlist: FakeWatchlistRepository(),
      ),
    );
    expect(find.text('Shows: coming soon'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.bookmark_border));
    await tester.pumpAndSettle();

    await tester.pumpAndSettle(); // the fake watchlist loads
    expect(find.text('Breaking Bad'), findsOneWidget);
    expect(find.text('Shows: coming soon'), findsNothing);
  });
}
