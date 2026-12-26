import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/day_progress.dart';
import 'package:terminasks/ui/board/hero/progress_cells.dart';
import 'package:terminasks/ui/board/hero/under_way_line.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

const String _progressName = 'progresso';
const String _openName = 'abertas';
const String _doneName = 'feitas';

/// What the open day adds up to: its progress, what is open and what is done.
class DaySummary extends StatelessWidget {
  /// Creates the summary of [progress].
  const DaySummary({required this.progress, super.key});

  // In characters, from the line on the left and between the two columns.
  static const double _padding = 3;
  static const double _columnGap = 2;

  /// How far the day is.
  final DayProgress progress;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    return Container(
      key: const ValueKey('summary'),
      // The container adds the line to this.
      padding: EdgeInsets.only(
        left: metrics.snap(_padding * metrics.bodyCharacter),
      ),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: colors.line, width: metrics.hairline),
        ),
      ),
      child: IntrinsicWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _SummaryRow(0, name: _progressName, value: _ProgressLine(progress)),
            _SummaryRow(
              1,
              name: _openName,
              value: _SummaryValue('${progress.open}'),
            ),
            _SummaryRow(
              2,
              name: _doneName,
              height:
                  TerminalTypography.bodyLine + TerminalTypography.smallLine,
              value: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SummaryValue('${progress.done} de ${progress.total}'),
                  UnderWayLine(progress.doing),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The bar of the progress and its percentage.
class _ProgressLine extends StatelessWidget {
  const _ProgressLine(this.progress);

  // From the top of the bar to the row of the percentage, below which it ends
  // 1 px, and between the two.
  static const double _barRise = 9;
  static const double _barGap = 6;

  final DayProgress progress;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:metrics, :typography) = TerminalTheme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: metrics.snap(typography.rowOf(typography.body) - _barRise),
            right: metrics.snap(_barGap),
          ),
          child: ProgressCells(progress: progress, key: const ValueKey('bar')),
        ),
        _SummaryValue('${progress.percent}%'),
      ],
    );
  }
}

/// One line of the summary: its name, and what it adds up to.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow(
    this.index, {
    required this.name,
    required this.value,
    this.height = TerminalTypography.bodyLine,
  });

  final int index;
  final String name;
  final Widget value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final character = metrics.bodyCharacter;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          key: ValueKey('label:$index'),
          // The longest of the three names, which are fixed.
          width: metrics.snap(_progressName.length * character),
          height: height,
          child: Text(
            name,
            softWrap: false,
            style: typography.body.copyWith(color: colors.fg2),
          ),
        ),
        SizedBox(width: metrics.snap(DaySummary._columnGap * character)),
        Expanded(
          child: KeyedSubtree(key: ValueKey('value:$index'), child: value),
        ),
      ],
    );
  }
}

/// A number of the summary.
class _SummaryValue extends StatelessWidget {
  const _SummaryValue(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return Text(
      text,
      softWrap: false,
      style: typography.body.copyWith(color: colors.fg),
    );
  }
}
