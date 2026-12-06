import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../auth/auth_model.dart';
import 'profile_photo.dart';
import 'settings_model.dart';

// The Settings tab (tab 2 of HomeScreen).
// Reads: SettingsModel. Contains: ProfilePhoto (Amina, R31).
// Leads to: SettingsModel.setDark / setHideEnded / setAvatar, and
// AuthModel.logout → Routes.login (sign out, R29).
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
        ],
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
