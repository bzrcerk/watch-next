import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../watchlist/watch_entry.dart';
import '../../watchlist/watchlist_model.dart';

// F5: data from both resources on one screen. ShowDetailScreen shows a TVMaze
// Show; this line adds the user's MockAPI WatchEntry for the same show.
// The join itself is WatchlistModel.entryFor (tested there).
class WatchProgressLine extends StatelessWidget {
  const WatchProgressLine({super.key, required this.showId});

  final int showId;

  @override
  Widget build(BuildContext context) {
    // select: rebuilds only when this show's entry changes (R18).
    final entry = context.select<WatchlistModel, WatchEntry?>(
      (m) => m.entryFor(showId),
    );
    if (entry == null) return const SizedBox.shrink();
    final progress = entry.progress;
    final percent = progress == null ? '' : ' · ${(progress * 100).round()}%';
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        'S${entry.season} · E${entry.episode} · ${entry.status.name}$percent',
      ),
    );
  }
}
