import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes.dart';
import '../../watchlist/watch_entry.dart';
import '../../watchlist/watched_show.dart';
import '../../watchlist/watchlist_model.dart';
import '../show.dart';

// F5 on ShowDetailScreen: "Your progress" for a show that is in the
// watchlist, composed by WatchedShow from both resources. Nothing when the
// show is not in the watchlist (AddToWatchlistButton covers that case).
// Tap → EntryFormScreen to update the progress.
class WatchProgressCard extends StatelessWidget {
  const WatchProgressCard({super.key, required this.show});

  final Show show;

  @override
  Widget build(BuildContext context) {
    // select: rebuilds only when this show's entry changes.
    final entry = context.select<WatchlistModel, WatchEntry?>(
      (m) => m.entryFor(show.id),
    );
    if (entry == null) return const SizedBox.shrink();
    final watched = WatchedShow(show, entry);
    final note = watched.airingNote;

    return Card(
      child: ListTile(
        leading: const Icon(Icons.bookmark),
        title: Text('Your progress: ${watched.progressLabel}'),
        subtitle: note == null ? null : Text(note),
        trailing: const Icon(Icons.edit),
        onTap: () =>
            Navigator.pushNamed(context, Routes.entryForm, arguments: entry),
      ),
    );
  }
}
