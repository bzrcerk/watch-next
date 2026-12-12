import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../../core/routes.dart';
import '../auth/auth_model.dart';
import '../auth/profile_photo.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => _signOut(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          ProfilePhoto(
            onChanged: (name) =>
                unawaited(context.read<SettingsModel>().setAvatar(name)),
          ),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: (value) =>
                unawaited(context.read<SettingsModel>().setDark(value)),
          ),
          SwitchListTile(
            title: const Text('Hide ended shows'),
            value: settings.hideEnded,
            onChanged: (value) =>
                unawaited(context.read<SettingsModel>().setHideEnded(value)),
          ),
          if (kDebugMode) _devHostField(context, settings.devHost),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => unawaited(Navigator.pushNamed(context, Routes.about)),
          ),
        ],
      ),
    );
  }

  Widget _devHostField(BuildContext context, String? devHost) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextFormField(
        initialValue: devHost,
        decoration: const InputDecoration(
          labelText: 'Developer: watchlist host',
          hintText: Env.watchlistHost,
          helperText: 'Empty = host from Env. Applies after a restart.',
        ),
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (value) =>
            unawaited(context.read<SettingsModel>().setDevHost(value)),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will need to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!context.mounted) return;
    await context.read<AuthModel>().logout();
  }
}
