import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import 'auth_model.dart';

// F3, R29: whenever the user goes from signed in to signed out (Sign out in
// Settings, or a 401 from any API), the whole stack is replaced by login.
// A widget and not the model, because models never navigate.
// Built in: main.dart, around MaterialApp (shares its navigatorKey).
class AuthRedirect extends StatefulWidget {
  const AuthRedirect({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<AuthRedirect> createState() => _AuthRedirectState();
}

class _AuthRedirectState extends State<AuthRedirect> {
  late final AuthModel _auth;
  late bool _wasSignedIn;

  @override
  void initState() {
    super.initState();
    _auth = context.read<AuthModel>(); // read, never watch, outside build
    _wasSignedIn = _auth.signedIn;
    _auth.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    final signedIn = _auth.signedIn;
    // Only the signed-in → signed-out step: several 401s at once, or a
    // second logout, do not push login again.
    final navigator = widget.navigatorKey.currentState;
    if (_wasSignedIn && !signedIn && navigator != null) {
      unawaited(navigator.pushNamedAndRemoveUntil(Routes.login, (_) => false));
    }
    _wasSignedIn = signedIn;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
