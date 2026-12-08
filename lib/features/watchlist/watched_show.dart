import '../shows/show.dart';
import 'watch_entry.dart';
import 'watch_status.dart';

// F5: the join of the two resources. A Show from the catalogue (TVMaze) with
// its WatchEntry from the collection (MockAPI), matched by showId.
// Built in: WatchProgressCard (ShowDetailScreen), from
// WatchlistModel.entryFor(show.id).
// Both getters need both sides, so they live here and not in either model.
class WatchedShow {
  const WatchedShow(this.show, this.entry);

  final Show show;
  final WatchEntry? entry; // null: the show is not in the watchlist

  // "S2 · E5 · watching · 8 %"; the percent only when the total is known.
  String? get progressLabel {
    final e = entry;
    if (e == null) return null;
    final label = 'S${e.season} · E${e.episode} · ${e.status.name}';
    final progress = e.progress;
    if (progress == null) return label;
    return '$label · ${(progress * 100).round()} %';
  }

  // What the catalogue says about the user's own status.
  String? get airingNote {
    final e = entry;
    if (e == null) return null;
    if (e.isFinished && show.isRunning) {
      return 'Still airing: new episodes may come';
    }
    final stillWatching =
        e.status == WatchStatus.watching || e.status == WatchStatus.planned;
    if (stillWatching && !show.isRunning) {
      return 'Ended: every episode is out';
    }
    return null;
  }
}
