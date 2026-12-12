import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/breakpoints.dart';
import '../../core/routes.dart';
import 'show.dart';
import 'widgets/add_to_watchlist_button.dart';
import 'widgets/watch_progress_card.dart';

class ShowDetailScreen extends StatelessWidget {
  const ShowDetailScreen({super.key, required this.show});

  final Show show;

  @override
  Widget build(BuildContext context) {
    final poster = show.image?.original ?? show.image?.medium;
    return Scaffold(
      appBar: AppBar(title: Text(show.name)),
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
      TextButton(
        onPressed: () => _open(context, show.url),
        child: const Text('Data: TVMaze'),
      ),
    ];
  }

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
