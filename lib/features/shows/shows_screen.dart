import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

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

// R27: from this width on, the list becomes a grid (tablet, landscape).
const kGridBreakpoint = 600.0;

// R21, R22: search through the API's own query, four states, pull to refresh.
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
    _debounce?.cancel(); // no search fires after the screen is gone (R12)
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(
      kSearchDebounce,
      () => context.read<ShowsModel>().search(text),
    );
  }

  // Done on the keyboard searches at once, without waiting for the debounce.
  void _onSubmitted(String text) {
    _debounce?.cancel();
    unawaited(context.read<ShowsModel>().search(text));
  }

  void _openDetail(Show show) => unawaited(
    Navigator.pushNamed(context, Routes.showDetail, arguments: show),
  );

  void _clear() {
    _search.clear();
    _onSubmitted('');
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ShowsModel>();
    final hideEnded = context.select<SettingsModel, bool>((s) => s.hideEnded);
    return Scaffold(
      appBar: AppBar(title: const Text('Shows')),
      body: Column(
        children: [
          Padding(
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
          ),
          // R30: only when the list came from the offline cache.
          if (model.fromCache) StaleBanner(onRetry: model.retry),
          Expanded(
            child: _body(model, model.visibleItems(hideEnded: hideEnded)),
          ),
        ],
      ),
    );
  }

  Widget _body(ShowsModel model, List<Show> shows) {
    final error = model.error;
    if (model.loading && model.items.isEmpty) return const LoadingView();
    if (error != null) {
      return ErrorView(
        message: errorMessage(error),
        onRetry: error is BadResponseException ? null : model.retry,
      );
    }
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
        onAction: _clear,
      );
    }
    return RefreshIndicator(
      onRefresh: model.retry,
      child: LayoutBuilder(
        builder: (context, constraints) =>
            constraints.maxWidth < kGridBreakpoint
            ? ListView.builder(
                itemCount: shows.length,
                itemBuilder: (context, i) => _tile(shows[i]),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 360,
                  mainAxisExtent: 80,
                ),
                itemCount: shows.length,
                itemBuilder: (context, i) => Card(child: _tile(shows[i])),
              ),
      ),
    );
  }

  Widget _tile(Show show) =>
      ShowTile(show: show, onTap: () => _openDetail(show));
}
