import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:watch_next_f/core/env.dart';
import 'package:watch_next_f/features/settings/about_screen.dart';

void main() {
  // R41: About shows version (build), mode, Env.name and both hosts.
  testWidgets('shows version, mode, env and hosts', (tester) async {
    PackageInfo.setMockInitialValues(
      appName: 'WatchNext',
      packageName: 'watch_next_f',
      version: '1.0.1',
      buildNumber: '2',
      buildSignature: '',
    );
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
    await tester.pumpAndSettle();

    expect(find.text('1.0.1 (2)'), findsOneWidget);
    expect(find.text('debug'), findsOneWidget); // tests run in debug
    expect(find.text(Env.name), findsOneWidget);
    expect(find.text(Env.showsHost), findsOneWidget);
    expect(find.text(Env.watchlistHost), findsOneWidget);
    expect(find.text('Data: TVMaze'), findsOneWidget);
  });
}
