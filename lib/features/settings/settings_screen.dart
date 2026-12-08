import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../../core/routes.dart';
import '../auth/auth_model.dart';
import 'profile_photo.dart';
import 'settings_model.dart';

// The Settings tab (tab 2 of HomeScreen).
// Reads: SettingsModel. Contains: ProfilePhoto (Amina, R31).
// Leads to: SettingsModel.setDark / setHideEnded / setAvatar, and
// AuthModel.logout → Routes.login (sign out, R29), Routes.about (R41).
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
          // R41: debug builds only; kDebugMode is a constant, so a release
          // build does not even contain this field.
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

  // Applied at the next start (main.dart builds the ApiClient once).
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

  // R29: sign out deletes the token and leaves no way back.
  Future<void> _signOut(BuildContext context) async {
    await context.read<AuthModel>().logout();
    if (!context.mounted) return;
    unawaited(
      Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false),
    );
  }
}
