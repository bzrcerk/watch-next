import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/error_message.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../watchlist/watch_entry.dart';
import '../watchlist/watchlist_model.dart';
import 'episode.dart';
import 'episodes_model.dart';

// Route: Routes.episodes (registered in main.dart, which also creates the
// EpisodesModel for this show and starts load() there, never in build()).
// Opened from: ShowDetailScreen, the "Episodes" button.
// R21: four states (loading / error / empty / data) through the shared views.
// When the show is in the watchlist, each numbered episode has a
// "Watched up to here" button (WatchlistModel.markWatchedUpTo).
class EpisodesScreen extends StatelessWidget {
  const EpisodesScreen({super.key, required this.showName});

  final String showName;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<EpisodesModel>();
    final entry = context.watch<WatchlistModel>().entryFor(model.showId);
    return Scaffold(
      appBar: AppBar(title: Text(showName)),
      body: _body(model, entry),
    );
  }

  // R21: exactly one of the four states.
  Widget _body(EpisodesModel model, WatchEntry? entry) {
    final error = model.error;

    // 1. Loading (the first time; a refresh keeps the old list on screen).
    if (model.loading && model.items.isEmpty) {
      return const LoadingView();
    }

    // 2. Error: the same exhaustive errorMessage as the other lists.
    if (error != null) {
      return ErrorView(
        message: errorMessage(error),
        onRetry: error is BadResponseException ? null : model.load,
      );
    }

    // 3. Empty: TVMaze has no episodes for this show yet.
    if (model.items.isEmpty) {
      return EmptyView(
        text: 'No episodes for $showName yet',
        actionLabel: 'Reload',
        onAction: model.load,
      );
    }

    // 4. Data, with pull to refresh.
    return RefreshIndicator(
      onRefresh: model.load,
      child: ListView.builder(
        itemCount: model.items.length,
        itemBuilder: (context, i) => _tile(context, model.items[i], entry),
      ),
    );
  }

  Widget _tile(BuildContext context, Episode episode, WatchEntry? entry) {
    final info = episode.infoLine;
    final number = episode.number;
    return ListTile(
      leading: Text(episode.code),
      title: Text(episode.name),
      subtitle: info.isEmpty ? null : Text(info),
      // A special has no number: it cannot be a point of progress.
      trailing: entry == null || number == null
          ? null
          : IconButton(
              tooltip: 'Watched up to here',
              icon: Icon(
                entry.hasWatched(episode.season, number)
                    ? Icons.check_circle
                    : Icons.check_circle_outline,
              ),
              onPressed: () => _markWatched(context, episode.season, number),
            ),
    );
  }

  Future<void> _markWatched(
    BuildContext context,
    int season,
    int number,
  ) async {
    final watchlist = context.read<WatchlistModel>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await watchlist.markWatchedUpTo(
        context.read<EpisodesModel>().showId,
        season: season,
        episode: number,
      );
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }
}
