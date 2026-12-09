import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/error_message.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'episode.dart';
import 'episodes_model.dart';

// Route: Routes.episodes (registered in main.dart, which also creates the
// EpisodesModel for this show and starts load() there, never in build()).
// Opened from: ShowDetailScreen, the "Episodes" button.
// R21: four states (loading / error / empty / data) through the shared views.
class EpisodesScreen extends StatelessWidget {
  const EpisodesScreen({super.key, required this.showName});

  final String showName;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<EpisodesModel>();
    return Scaffold(
      appBar: AppBar(title: Text(showName)),
      body: _body(model),
    );
  }

  // R21: exactly one of the four states.
  Widget _body(EpisodesModel model) {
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
        itemBuilder: (context, i) => _tile(model.items[i]),
      ),
    );
  }

  Widget _tile(Episode episode) {
    final info = episode.infoLine;
    return ListTile(
      leading: Text(episode.code),
      title: Text(episode.name),
      subtitle: info.isEmpty ? null : Text(info),
    );
  }
}
