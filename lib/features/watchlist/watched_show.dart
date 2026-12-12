import '../shows/show.dart';
import 'watch_entry.dart';
import 'watch_status.dart';

class WatchedShow {
  const WatchedShow(this.show, this.entry);

  final Show show;
  final WatchEntry? entry;

  String? get progressLabel {
    final e = entry;
    if (e == null) return null;
    final label = 'S${e.season} · E${e.episode} · ${e.status.name}';
    final progress = e.progress;
    if (progress == null) return label;
    return '$label · ${(progress * 100).round()} %';
  }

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
