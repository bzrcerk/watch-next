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

    if (model.loading && model.items.isEmpty) {
      return const LoadingView();
    }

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

    return RefreshIndicator(
      onRefresh: model.load,
      child: _results(model.sorted),
    );
  }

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
            mainAxisExtent: MediaQuery.textScalerOf(context).scale(80),
          ),
          itemCount: entries.length,
          itemBuilder: (context, i) =>
              Card(child: _tile(context, entries[i], oneLine: true)),
        );
      },
    );
  }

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
