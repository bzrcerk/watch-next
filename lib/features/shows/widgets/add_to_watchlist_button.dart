import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/error_message.dart';
import '../../watchlist/watch_entry.dart';
import '../../watchlist/watch_status.dart';
import '../../watchlist/watchlist_model.dart';
import '../show.dart';

// R18, R26: "a show cannot be added twice" and one request per tap.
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
    return FilledButton.icon(
      onPressed: saving ? null : () => _add(context),
      icon: saving
          ? const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.bookmark_add_outlined),
      label: const Text('Add to watchlist'),
    );
  }

  Future<void> _add(BuildContext context) async {
    // TEAM.md §2: how a Show becomes a new WatchEntry. MockAPI sets the id.
    final entry = WatchEntry(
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
    try {
      final saved = await context.read<WatchlistModel>().create(entry);
      if (saved == null || !context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Added ${saved.showName}')));
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }
}
