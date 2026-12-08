import 'package:material_ui/material_ui.dart';

import '../features/settings/settings_screen.dart';
import '../features/shows/shows_screen.dart';
import '../features/watchlist/watchlist_screen.dart';

// Route: Routes.shows (after login). R28: the main navigation:
// a NavigationBar with three tabs, Shows · Watchlist · Settings.
// IndexedStack keeps each tab's state (search text, scroll position) when the
// user switches tabs.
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
        children: [
          const ShowsScreen(),
          WatchlistScreen(onGoToShows: () => setState(() => _tab = 0)),
          const SettingsScreen(),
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
