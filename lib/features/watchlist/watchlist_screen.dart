import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/error_message.dart';
import '../../core/breakpoints.dart';
import '../../core/routes.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'watch_entry.dart';
import 'watchlist_model.dart';

// The Watchlist tab (tab 1 of HomeScreen).
// Reads: WatchlistModel.
// Leads to: EntryFormScreen (tap on an entry, Routes.entryForm) and
// WatchlistModel.delete (swipe left or the Remove button, after a dialog).
// R21: four states through the shared views. R23: delete asks first.
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key, required this.onGoToShows});

  // HomeScreen switches to the Shows tab ("Go to Shows" on the empty list).
  final VoidCallback onGoToShows;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<WatchlistModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Watchlist')),
      body: _body(context, model),
    );
  }

  // R21: exactly one of the four states.
  Widget _body(BuildContext context, WatchlistModel model) {
    final error = model.error;

    // 1. Loading (the first time; a refresh keeps the old list on screen).
    if (model.loading && model.items.isEmpty) {
      return const LoadingView();
    }

    // 2. Error; no Retry for BadResponseException.
    if (error != null) {
      return ErrorView(
        message: errorMessage(error),
        onRetry: error is BadResponseException ? null : model.load,
      );
    }

    // 3. Empty.
    if (model.items.isEmpty) {
      return EmptyView(
        text: 'Your watchlist is empty',
        actionLabel: 'Go to Shows',
        onAction: onGoToShows,
      );
    }

    // 4. Data, sorted by name, with pull to refresh.
    return RefreshIndicator(
      onRefresh: model.load,
      child: _results(model.sorted),
    );
  }

  // F6: LayoutBuilder gives the width the list really has; from
  // kGridBreakpoint on, the entries become a grid of cards.
  Widget _results(List<WatchEntry> entries) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!useGrid(context, constraints.maxWidth)) {
          return ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, i) => _tile(context, entries[i]),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 360,
            // F6: the card grows with the system font; a fixed 80 cuts the
            // second line off at 2×.
            mainAxisExtent: MediaQuery.textScalerOf(context).scale(80),
          ),
          itemCount: entries.length,
          itemBuilder: (context, i) =>
              Card(child: _tile(context, entries[i], oneLine: true)),
        );
      },
    );
  }

  // One entry. Swipe left = delete; the row leaves only when the server
  // confirmed the delete (confirmDismiss waits for _delete).
  // oneLine: in a grid cell the height is fixed, so the texts get one line
  // and "…" instead of wrapping out of the card (F6).
  Widget _tile(BuildContext context, WatchEntry entry, {bool oneLine = false}) {
    final maxLines = oneLine ? 1 : null;
    final overflow = oneLine ? TextOverflow.ellipsis : null;
    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      background: _swipeBackground(context),
      confirmDismiss: (_) => _delete(context, entry),
      child: ListTile(
        onTap: () => _edit(context, entry),
        title: Text(entry.showName, maxLines: maxLines, overflow: overflow),
        subtitle: Text(
          'S${entry.season} · E${entry.episode} · ${entry.status.name}',
          maxLines: maxLines,
          overflow: overflow,
        ),
        // The same confirm + delete as the swipe; a second tap while the
        // request is in flight sends nothing (WatchlistModel, R26).
        trailing: IconButton(
          tooltip: 'Remove',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => unawaited(_delete(context, entry)),
        ),
      ),
    );
  }

  Widget _swipeBackground(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.errorContainer,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: const Icon(Icons.delete),
    );
  }

  // R25: the form pops with the saved entry, or null when the user left.
  Future<void> _edit(BuildContext context, WatchEntry entry) async {
    final saved = await Navigator.pushNamed<WatchEntry>(
      context,
      Routes.entryForm,
      arguments: entry,
    );
    if (saved == null) return;
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Saved ${saved.showName}')));
  }

  // R23: ask, then delete on the server. True when the entry is gone.
  Future<bool> _delete(BuildContext context, WatchEntry entry) async {
    final confirmed = await _confirmDelete(context, entry);
    if (!confirmed) return false;
    if (!context.mounted) return false;
    try {
      return await context.read<WatchlistModel>().delete(entry.id);
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
      return false;
    }
  }

  // showDialog<bool>: true = Remove, false = Cancel, null = tapped outside.
  Future<bool> _confirmDelete(BuildContext context, WatchEntry entry) async {
    final answer = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${entry.showName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    return answer == true;
  }
}
