import 'package:flutter/material.dart';

import '../features/watchlist/watchlist_screen.dart';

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
        // Phase 2 / 3 replace the placeholders with ShowsScreen and
        // SettingsScreen.
        children: [
          _placeholder('Shows'),
          WatchlistScreen(onGoToShows: () => setState(() => _tab = 0)),
          _placeholder('Settings'),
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
}

// ponytail: a function, not a class (one class per file, R34); goes away when
// the last real tab screen lands.
Widget _placeholder(String title) => Scaffold(
  appBar: AppBar(title: Text(title)),
  body: Center(child: Text('$title: coming soon')),
);
