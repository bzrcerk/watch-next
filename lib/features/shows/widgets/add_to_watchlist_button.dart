import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/error_message.dart';
import '../../watchlist/watch_entry.dart';
import '../../watchlist/watch_status.dart';
import '../../watchlist/watchlist_model.dart';
import '../show.dart';

// "Add to watchlist" on ShowDetailScreen. The bridge between the two
// features: a Show (TVMaze) becomes a WatchEntry (MockAPI) through
// WatchlistModel.create.
// R18: select. R26: disabled with a spinner while saving. R36: a show cannot
// be added twice.
class AddToWatchlistButton extends StatelessWidget {
  const AddToWatchlistButton({super.key, required this.show});

  final Show show;

  @override
  Widget build(BuildContext context) {
    // select, not watch: this button rebuilds only when these two answers
    // change, not on every WatchlistModel change (other entries, loading).
    final added = context.select<WatchlistModel, bool>(
      (m) => m.contains(show.id),
    );
    final saving = context.select<WatchlistModel, bool>((m) => m.saving);

    if (added) {
      return const FilledButton.tonal(
        onPressed: null,
        child: Text('In your watchlist'),
      );
    }
    if (saving) {
      return FilledButton.icon(
        onPressed: null,
        icon: const SizedBox.square(
          dimension: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        label: const Text('Add to watchlist'),
      );
    }
    return FilledButton.icon(
      onPressed: () => _add(context),
      icon: const Icon(Icons.bookmark_add_outlined),
      label: const Text('Add to watchlist'),
    );
  }

  Future<void> _add(BuildContext context) async {
    final model = context.read<WatchlistModel>();
    try {
      final saved = await model.create(_newEntry());
      if (saved == null) return; // nothing was sent (already added / busy)
      if (!context.mounted) return;
      _snack(context, 'Added ${saved.showName}');
    } on ApiException catch (e) {
      if (!context.mounted) return;
      _snack(context, errorMessage(e));
    }
  }

  // TEAM.md §2: how a Show becomes a new WatchEntry. MockAPI sets the id.
  WatchEntry _newEntry() {
    return WatchEntry(
      id: '',
      showId: show.id,
      showName: show.name,
      posterUrl: show.image?.medium,
      status: WatchStatus.planned,
      season: 1,
      episode: 0,
      startedAt: DateTime.now(),
      note: '',
    );
  }

  void _snack(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
