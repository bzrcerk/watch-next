import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/breakpoints.dart';
import '../../core/routes.dart';
import 'show.dart';
import 'widgets/add_to_watchlist_button.dart';
import 'widgets/watch_progress_card.dart';

// Route: Routes.showDetail (registered in main.dart).
// Opened from: ShowsScreen, tap on a ShowTile; the Show is the route argument.
// No request is made here: everything comes from that Show.
// Leads to: EpisodesScreen (Routes.episodes), the official site / TVMaze page
// (launchUrl, R27), WatchlistModel.create (AddToWatchlistButton) and
// EntryFormScreen (WatchProgressCard, when the show is already in the watchlist).
class ShowDetailScreen extends StatelessWidget {
  const ShowDetailScreen({super.key, required this.show});

  final Show show;

  @override
  Widget build(BuildContext context) {
    final poster = show.image?.original ?? show.image?.medium;
    return Scaffold(
      appBar: AppBar(title: Text(show.name)),
      // F6: the same breakpoint as the Shows grid. Narrow: poster on top;
      // wide: poster on the left, the text scrolls beside it.
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < kGridBreakpoint) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (poster != null)
                  Center(child: Image.network(poster, height: 300)),
                ..._info(context),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (poster != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Image.network(poster, width: 240),
                ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: _info(context),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Everything except the poster, the same in both layouts.
  List<Widget> _info(BuildContext context) {
    final site = show.officialSite;
    final network = show.networkLabel;
    final schedule = show.scheduleLabel;
    final rating = show.rating;
    return [
      const SizedBox(height: 16),
      Text(show.name, style: Theme.of(context).textTheme.headlineSmall),
      Text(show.infoLine),
      const SizedBox(height: 8),
      if (network != null) Text(network),
      if (schedule != null) Text(schedule),
      if (rating != null) Text('Rating $rating'),
      const SizedBox(height: 16),
      AddToWatchlistButton(show: show),
      // F5: the user's own entry for this show, joined in WatchedShow.
      WatchProgressCard(show: show),
      TextButton.icon(
        onPressed: () => unawaited(
          Navigator.pushNamed(context, Routes.episodes, arguments: show),
        ),
        icon: const Icon(Icons.list),
        label: const Text('Episodes'),
      ),
      if (site != null)
        TextButton.icon(
          onPressed: () => _open(context, site),
          icon: const Icon(Icons.open_in_new),
          label: const Text('Official site'),
        ),
      const SizedBox(height: 16),
      Text(show.plainSummary),
      const SizedBox(height: 16),
      // TVMaze licence (CC BY-SA 4.0): credit with a link back.
      TextButton(
        onPressed: () => _open(context, show.url),
        child: const Text('Data: TVMaze'),
      ),
    ];
  }

  // R27: launchUrl answers false when nothing can open the link.
  Future<void> _open(BuildContext context, String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (opened) return;
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Could not open $url')));
  }
}
