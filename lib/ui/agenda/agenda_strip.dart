import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_day.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/agenda/agenda_row.dart';
import 'package:terminasks/ui/agenda/grid/agenda_grid_painter.dart';
import 'package:terminasks/ui/shared/focus/focus_place.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// A strip over the hours, with its name and the chips of each day, and a line
/// below. It takes the size that it is given.
class AgendaStrip extends StatelessWidget {
  /// Creates the strip called [label].
  const AgendaStrip({
    required this.label,
    required this.isLate,
    required this.chips,
    required this.openIndex,
    required this.weights,
    required this.chipBuilder,
    super.key,
  });

  /// What is written in the column of the hours.
  final String label;

  /// Whether it is the strip of the late tasks, named in red.
  final bool isLate;

  /// The chips of each of the seven days, from Monday.
  final List<List<AgendaChip>> chips;

  /// Which of the days is the open one; -1 when it is none of them.
  final int openIndex;

  /// How much of the width each day takes, from Monday.
  final List<double> weights;

  /// Draws a chip, which fills the box that it gets.
  final Widget Function(AgendaChip chip, {required bool isLate}) chipBuilder;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    return ColoredBox(
      color: colors.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: AgendaRow(
              weights: weights,
              corner: _Label(label, isLate: isLate),
              days: [
                for (final (index, day) in chips.indexed)
                  _Day(strip: this, index: index, chips: day),
              ],
            ),
          ),
          SizedBox(
            height: metrics.hairline,
            child: ColoredBox(color: colors.line),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.label, {required this.isLate});

  static const double _right = 12;

  final String label;
  final bool isLate;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    return Container(
      key: const ValueKey('label'),
      alignment: Alignment.topRight,
      padding: EdgeInsets.only(
        top: metrics.snap(agendaStripLabelTop),
        right: metrics.snap(_right),
      ),
      child: Text(
        label,
        textAlign: TextAlign.right,
        style: typography.small.copyWith(
          color: isLate ? colors.red : colors.fg3,
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.strip, required this.index, required this.chips});

  static const double _side = 2;

  final AgendaStrip strip;
  final int index;
  final List<AgendaChip> chips;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final side = metrics.snap(_side);
    return CustomPaint(
      key: ValueKey('day:$index'),
      painter: AgendaGridPainter(
        colors: colors,
        metrics: metrics,
        isOpen: index == strip.openIndex,
      ),
      child: Stack(
        children: [
          for (final (place, chip) in chips.indexed)
            Positioned(
              // Not a text: a part of the gabarito has no key around it.
              key: ValueKey((chip.task.id,)),
              left: metrics.hairline + side,
              right: side,
              // Put on a whole pixel by itself: a sum of rounded chips and gaps
              // would drift, and in a full day the last one would leave.
              top: metrics.snap(
                agendaStripPadding + place * (agendaChipHeight + agendaChipGap),
              ),
              height: metrics.snap(agendaChipHeight),
              child: FocusPlace(
                place,
                child: strip.chipBuilder(chip, isLate: strip.isLate),
              ),
            ),
        ],
      ),
    );
  }
}
