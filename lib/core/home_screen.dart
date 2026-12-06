import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../features/auth/auth_model.dart';
import '../features/settings/profile_photo.dart';
import '../features/shows/shows_screen.dart';
import '../features/watchlist/watchlist_screen.dart';
import 'routes.dart';

// R28: the main navigation. IndexedStack keeps each tab's state (search text,
// scroll position) when the user switches tabs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        // Phase 3 replaces the Settings placeholder with SettingsScreen.
        children: [
          const ShowsScreen(),
          WatchlistScreen(onGoToShows: () => setState(() => _tab = 0)),
          _placeholder(
            'Settings',
            actions: [
              IconButton(
                tooltip: 'Sign out',
                icon: const Icon(Icons.logout),
                onPressed: _signOut,
              ),
            ],
            body: const ProfilePhoto(),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (tab) => setState(() => _tab = tab),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.tv), label: 'Shows'),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Watchlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  // R29: sign out deletes the token and leaves no way back. Moves into
  // Nikita's SettingsScreen when it replaces the placeholder (with ProfilePhoto).
  Future<void> _signOut() async {
    await context.read<AuthModel>().logout();
    if (!mounted) return;
    unawaited(
      Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false),
    );
  }
}

// ponytail: a function, not a class (one class per file, R34); goes away when
// the last real tab screen lands.
Widget _placeholder(String title, {List<Widget>? actions, Widget? body}) =>
    Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: Center(child: body ?? Text('$title: coming soon')),
    );
