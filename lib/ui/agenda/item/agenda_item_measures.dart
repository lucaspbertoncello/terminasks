import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_box.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// From the sides of a block or of a chip to what is in it.
const double agendaSides = 9;

/// Between the box, the tag and the title of a block or of a chip.
const double agendaGap = 8;

/// What can be clicked of the box of a block or of a chip whose box starts
/// [boxTop] below its top, on the screen of [metrics].
Rect agendaBoxArea(double boxTop, TerminalMetrics metrics) {
  final reach = metrics.snap(AgendaTaskBox.reach);
  final side = metrics.snap(AgendaTaskBox.area);
  return Rect.fromLTWH(
    metrics.snap(agendaSides) - reach,
    boxTop - reach,
    side,
    side,
  );
}
