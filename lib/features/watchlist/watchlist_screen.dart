import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/error_message.dart';
import '../../core/routes.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'watch_entry.dart';
import 'watchlist_model.dart';

// R21, R23: four states, delete after a confirm dialog.
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key, required this.onGoToShows});

  final VoidCallback onGoToShows;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<WatchlistModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Watchlist')),
      body: _body(context, model),
    );
  }

  Widget _body(BuildContext context, WatchlistModel model) {
    final error = model.error;
    if (model.loading && model.items.isEmpty) return const LoadingView();
    if (error != null) {
      return ErrorView(
        message: errorMessage(error),
        onRetry: error is BadResponseException ? null : model.load,
      );
    }
    if (model.items.isEmpty) {
      return EmptyView(
        text: 'Your watchlist is empty',
        actionLabel: 'Go to Shows',
        onAction: onGoToShows,
      );
    }
    final entries = model.sorted;
    return RefreshIndicator(
      onRefresh: model.load,
      child: ListView.builder(
        itemCount: entries.length,
        itemBuilder: (context, i) => _tile(context, entries[i]),
      ),
    );
  }

  Widget _tile(BuildContext context, WatchEntry entry) => Dismissible(
    key: ValueKey(entry.id),
    direction: DismissDirection.endToStart,
    background: Container(
      color: Theme.of(context).colorScheme.errorContainer,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: const Icon(Icons.delete),
    ),
    // The tile leaves only when the server confirmed the delete.
    confirmDismiss: (_) => _delete(context, entry),
    child: ListTile(
      onTap: () => _edit(context, entry),
      title: Text(entry.showName),
      subtitle: Text(
        'S${entry.season} · E${entry.episode} · ${entry.status.name}',
      ),
      // The same confirm + delete as the swipe; a second tap while the request
      // is in flight sends nothing (WatchlistModel._save, R26).
      trailing: IconButton(
        tooltip: 'Remove',
        icon: const Icon(Icons.delete_outline),
        onPressed: () => unawaited(_delete(context, entry)),
      ),
    ),
  );

  // R25: the form pops with the saved entry, or null when the user left.
  Future<void> _edit(BuildContext context, WatchEntry entry) async {
    final saved = await Navigator.pushNamed<WatchEntry>(
      context,
      Routes.entryForm,
      arguments: entry,
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Saved ${saved.showName}')));
  }

  Future<bool> _delete(BuildContext context, WatchEntry entry) async {
    final confirmed = await showDialog<bool>(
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
    if (confirmed != true || !context.mounted) return false;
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
}
