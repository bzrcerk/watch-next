import 'package:material_ui/material_ui.dart';

// R21: the loading state. Used by: ShowsScreen, WatchlistScreen.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
