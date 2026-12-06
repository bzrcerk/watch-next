import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'show.dart';
import 'widgets/add_to_watchlist_button.dart';

// R27: nested data (network → country), links through launchUrl.
// The Show arrives as the route argument; no request is made here.
class ShowDetailScreen extends StatelessWidget {
  const ShowDetailScreen({super.key, required this.show});

  final Show show;

  @override
  Widget build(BuildContext context) {
    final poster = show.image?.original ?? show.image?.medium;
    final site = show.officialSite;
    final rating = show.rating;
    return Scaffold(
      appBar: AppBar(title: Text(show.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (poster != null) Center(child: Image.network(poster, height: 300)),
          const SizedBox(height: 16),
          Text(show.name, style: Theme.of(context).textTheme.headlineSmall),
          Text(
            [
              show.yearsLabel,
              show.genres.join(', '),
            ].where((part) => part.isNotEmpty).join(' · '),
          ),
          const SizedBox(height: 8),
          ..._facts(rating),
          const SizedBox(height: 16),
          AddToWatchlistButton(show: show),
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
        ],
      ),
    );
  }

  List<Widget> _facts(double? rating) {
    final network = show.network;
    final country = network?.country;
    final schedule = show.schedule;
    return [
      if (network != null)
        Text(
          country == null ? network.name : '${network.name} · ${country.name}',
        ),
      if (schedule.days.isNotEmpty)
        Text('${schedule.days.join(', ')} ${schedule.time}'.trim()),
      if (rating != null) Text('Rating $rating'),
    ];
  }

  // R27: launchUrl answers false when nothing can open the link.
  Future<void> _open(BuildContext context, String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (opened || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Could not open $url')));
  }
}
