import 'package:material_ui/material_ui.dart';

// R30: shown above the list only when the data came from the offline cache.
// Used by: ShowsScreen (when ShowsModel.fromCache is true).
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialBanner(
      leading: const Icon(Icons.cloud_off),
      content: const Text('Offline: showing saved results'),
      actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
    );
  }
}
