import 'package:material_ui/material_ui.dart';

// R27, F6: from this width on, a list becomes a grid (tablet, landscape).
const kGridBreakpoint = 600.0;

// A grid only when its columns stay wide enough for the text: with the
// largest system font (2×) a 900 px tablet counts as 450 px and keeps the
// list, so long names wrap instead of being cut off.
// Used by: ShowsScreen and WatchlistScreen, inside their LayoutBuilder.
bool useGrid(BuildContext context, double width) {
  final textScale = MediaQuery.textScalerOf(context).scale(1);
  return width / textScale >= kGridBreakpoint;
}
