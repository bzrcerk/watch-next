import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import 'auth_model.dart';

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
    _auth = context.read<AuthModel>();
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
    final navigator = widget.navigatorKey.currentState;
    if (_wasSignedIn && !signedIn && navigator != null) {
      unawaited(navigator.pushNamedAndRemoveUntil(Routes.login, (_) => false));
    }
    _wasSignedIn = signedIn;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
