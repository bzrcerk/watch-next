import 'package:material_ui/material_ui.dart';

import '../show.dart';

// One row of the shows list: poster, name, years and genres.
class ShowTile extends StatelessWidget {
  const ShowTile({super.key, required this.show, this.onTap});

  final Show show;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final poster = show.image?.medium;
    return ListTile(
      onTap: onTap,
      leading: poster == null
          ? const Icon(Icons.tv, size: 40)
          : Image.network(poster, width: 40, fit: BoxFit.cover),
      title: Text(show.name),
      subtitle: Text(
        [
          show.yearsLabel,
          show.genres.join(', '),
        ].where((part) => part.isNotEmpty).join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
