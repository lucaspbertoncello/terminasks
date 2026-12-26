import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/agenda/resize/day_width_grip.dart';
import 'package:terminasks/ui/shared/focus/focus_place.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A row of the agenda: what is left of the days, in the column of the hours,
/// and the seven days beside it, from Monday.
///
/// The header, the strips and the hours share its widths, and Tab goes through
/// each of them day by day. It takes the size that it is given.
class AgendaRow extends StatelessWidget {
  /// Creates the row of [corner] and of the seven [days].
  const AgendaRow({
    required this.weights,
    required this.corner,
    required this.days,
    this.gripBuilder,
    super.key,
  });

  /// How much of the width each day takes, from Monday.
  final List<double> weights;

  /// What goes in the column of the hours.
  final Widget corner;

  /// What goes in each day.
  final List<Widget> days;

  /// Draws, over the days, the border after each one but the last. Without it
  /// they are not dragged here.
  final DayWidthGripBuilder? gripBuilder;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return LayoutBuilder(
      builder: (_, constraints) {
        final edges = dayEdges(
          width: constraints.maxWidth,
          weights: weights,
          metrics: metrics,
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: edges.first,
              child: corner,
            ),
            for (final (index, day) in days.indexed)
              Positioned(
                left: edges[index],
                top: 0,
                bottom: 0,
                width: edges[index + 1] - edges[index],
                child: FocusPlace(index, child: day),
              ),
            if (gripBuilder case final gripBuilder?)
              for (var border = 0; border < days.length - 1; border++)
                Positioned(
                  left:
                      edges[border + 1] - metrics.snap(DayWidthGrip.beforeLine),
                  top: 0,
                  bottom: 0,
                  width: metrics.snap(DayWidthGrip.width),
                  child: gripBuilder(border, edges),
                ),
          ],
        );
      },
    );
  }
}
