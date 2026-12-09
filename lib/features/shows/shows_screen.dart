import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/breakpoints.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/error_message.dart';
import '../../core/routes.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/stale_banner.dart';
import '../settings/settings_model.dart';
import 'show.dart';
import 'shows_model.dart';
import 'widgets/show_tile.dart';

// R22: typing waits this long before it asks TVMaze (429 above ~20 calls/10 s).
const kSearchDebounce = Duration(milliseconds: 400);

// The Shows tab (tab 0 of HomeScreen).
// Reads: ShowsModel (the search), SettingsModel ("Hide ended shows").
// Leads to: ShowDetailScreen (tap on a show, Routes.showDetail).
// R21: four states (loading / error / empty / data) through the shared views.
class ShowsScreen extends StatefulWidget {
  const ShowsScreen({super.key});

  @override
  State<ShowsScreen> createState() => _ShowsScreenState();
}

class _ShowsScreenState extends State<ShowsScreen> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel(); // R12: no search fires after the screen is gone
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  // ---- Callbacks -----------------------------------------------------------

  // Every key press restarts the timer; the search runs 400 ms after the last.
  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(kSearchDebounce, () {
      unawaited(context.read<ShowsModel>().search(text));
    });
  }

  // Done on the keyboard searches at once, without waiting.
  void _onSubmitted(String text) {
    _debounce?.cancel();
    unawaited(context.read<ShowsModel>().search(text));
  }

  void _clearSearch() {
    _search.clear();
    _onSubmitted('');
  }

  void _openDetail(Show show) {
    unawaited(Navigator.pushNamed(context, Routes.showDetail, arguments: show));
  }

  // ---- Build ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ShowsModel>();
    final hideEnded = context.select<SettingsModel, bool>((s) => s.hideEnded);
    final shows = model.visibleItems(hideEnded: hideEnded);

    return Scaffold(
      appBar: AppBar(title: const Text('Shows')),
      body: Column(
        children: [
          _searchField(),
          // R30: only when the list came from the offline cache.
          if (model.fromCache) StaleBanner(onRetry: model.retry),
          Expanded(child: _body(model, shows)),
        ],
      ),
    );
  }

  Widget _searchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: TextField(
        controller: _search,
        focusNode: _searchFocus,
        textInputAction: TextInputAction.search,
        onChanged: _onChanged,
        onSubmitted: _onSubmitted,
        onTapOutside: (_) => _searchFocus.unfocus(),
        decoration: const InputDecoration(
          hintText: 'Search series',
          prefixIcon: Icon(Icons.search),
        ),
      ),
    );
  }

  // R21: exactly one of the four states.
  Widget _body(ShowsModel model, List<Show> shows) {
    final error = model.error;

    // 1. Loading (the first time; a refresh keeps the old list on screen).
    if (model.loading && model.items.isEmpty) {
      return const LoadingView();
    }

    // 2. Error. The text comes from errorMessage (one exhaustive switch);
    // no Retry for BadResponseException: retrying cannot fix a bad body.
    if (error != null) {
      return ErrorView(
        message: errorMessage(error),
        onRetry: error is BadResponseException ? null : model.retry,
      );
    }

    // 3. Empty: nothing typed yet, or nothing found.
    if (model.query.isEmpty) {
      return EmptyView(
        text: 'Search for a series',
        actionLabel: 'Search',
        onAction: _searchFocus.requestFocus,
      );
    }
    if (shows.isEmpty) {
      return EmptyView(
        text: 'No series match "${model.query}"',
        actionLabel: 'Clear search',
        onAction: _clearSearch,
      );
    }

    // 4. Data, with pull to refresh (R22).
    return RefreshIndicator(onRefresh: model.retry, child: _results(shows));
  }

  // R27: LayoutBuilder gives the width the list really has.
  Widget _results(List<Show> shows) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!useGrid(context, constraints.maxWidth)) {
          return _list(shows);
        }
        return _grid(shows);
      },
    );
  }

  Widget _list(List<Show> shows) {
    return ListView.builder(
      itemCount: shows.length,
      itemBuilder: (context, i) => _tile(shows[i]),
    );
  }

  Widget _grid(List<Show> shows) {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 360,
        // F6: the card grows with the system font; a fixed 80 cuts the
        // second line off at 2×.
        mainAxisExtent: MediaQuery.textScalerOf(context).scale(80),
      ),
      itemCount: shows.length,
      itemBuilder: (context, i) => Card(child: _tile(shows[i])),
    );
  }

  Widget _tile(Show show) {
    return ShowTile(show: show, onTap: () => _openDetail(show));
  }
}
