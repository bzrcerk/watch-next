import 'package:material_ui/material_ui.dart';

import '../show.dart';

// One show in the list or the grid: poster, name, years and genres.
// Used by: ShowsScreen. Tapping it opens ShowDetailScreen (onTap).
class ShowTile extends StatelessWidget {
  const ShowTile({super.key, required this.show, this.onTap});

  final Show show;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: _poster(),
      title: Text(show.name),
      subtitle: Text(
        show.infoLine,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _poster() {
    final url = show.image?.medium;
    if (url == null) return const Icon(Icons.tv, size: 40);
    return Image.network(url, width: 40, fit: BoxFit.cover);
  }
}
