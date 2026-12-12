import 'package:material_ui/material_ui.dart';

const kGridBreakpoint = 600.0;

bool useGrid(BuildContext context, double width) {
  final textScale = MediaQuery.textScalerOf(context).scale(1);
  return width / textScale >= kGridBreakpoint;
}
