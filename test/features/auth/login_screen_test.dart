import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:watch_next_f/core/routes.dart';
import 'package:watch_next_f/core/storage/secure_store.dart';
import 'package:watch_next_f/features/auth/auth_model.dart';
import 'package:watch_next_f/features/auth/fake_auth_repository.dart';
import 'package:watch_next_f/features/auth/login_screen.dart';

class _MemoryStore implements SecureStore {
  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String token) async => this.token = token;

  @override
  Future<void> deleteToken() async => token = null;
}

const _delay = Duration(milliseconds: 100);

Future<_MemoryStore> _pump(WidgetTester tester, {bool refuse = false}) async {
  final store = _MemoryStore();
  final auth = AuthModel(
    FakeAuthRepository(delay: _delay, refuse: refuse),
    store,
    signedIn: false,
  );
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: auth,
      child: MaterialApp(
        home: const LoginScreen(),
        routes: {Routes.shows: (_) => const Text('Shows')},
      ),
    ),
  );
  return store;
}

Future<void> _signIn(WidgetTester tester, String email, String password) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Password'),
    password,
  );
  await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
  await tester.pump();
}

void main() {
  testWidgets('validators: email and 8+ characters, nothing is sent', (
    tester,
  ) async {
    final store = await _pump(tester);
    await _signIn(tester, 'nope', 'short');

    expect(find.text('Enter an email'), findsOneWidget);
    expect(find.text('At least 8 characters'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(store.token, isNull);
  });

  testWidgets('accepted: spinner on a disabled button, then Shows', (
    tester,
  ) async {
    final store = await _pump(tester);
    await _signIn(tester, 'a@b.kz', '12345678');

    // R26: in flight, the button is disabled and shows a small spinner.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);

    await tester.pump(_delay);
    await tester.pumpAndSettle();
    expect(find.text('Shows'), findsOneWidget);
    expect(store.token, startsWith('tok_'));
  });

  testWidgets('refused: an error message, the button is back', (tester) async {
    final store = await _pump(tester, refuse: true);
    await _signIn(tester, 'a@b.kz', '12345678');
    await tester.pump(_delay);
    await tester.pumpAndSettle();

    expect(find.text('Wrong email or password'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    expect(store.token, isNull);
  });
}
