import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import 'auth_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _emailField(),
            const SizedBox(height: 12),
            _passwordField(),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            _signInButton(),
          ],
        ),
      ),
    );
  }

  Widget _emailField() {
    return TextFormField(
      controller: _email,
      decoration: const InputDecoration(labelText: 'Email'),
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.email],
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: _validateEmail,
    );
  }

  Widget _passwordField() {
    return TextFormField(
      controller: _password,
      decoration: const InputDecoration(labelText: 'Password'),
      obscureText: true,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _submit(),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: _validatePassword,
    );
  }

  Widget _signInButton() {
    if (_busy) {
      return const FilledButton(
        onPressed: null,
        child: SizedBox.square(
          dimension: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return FilledButton(onPressed: _submit, child: const Text('Sign in'));
  }

  String? _validateEmail(String? text) {
    if ((text ?? '').contains('@')) return null;
    return 'Enter an email';
  }

  String? _validatePassword(String? text) {
    if ((text ?? '').length >= 8) return null;
    return 'At least 8 characters';
  }

  Future<void> _submit() async {
    if (_busy) return;
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    final ok = await context.read<AuthModel>().login(
      _email.text.trim(),
      _password.text,
    );
    if (!mounted) return;

    if (ok) {
      unawaited(Navigator.pushReplacementNamed(context, Routes.shows));
      return;
    }
    setState(() {
      _busy = false;
      _error = 'Wrong email or password';
    });
  }
}
