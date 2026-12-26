import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/heatmap/heat_stat.dart';
import 'package:terminasks/ui/heatmap/detail/stat_value.dart';
import 'package:terminasks/ui/shared/whole_columns/whole_columns.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

// How many numbers a line has, and what stays between two of them.
const int _inLine = 3;
const double _columnGap = 24;

/// The numbers of the summary, three on each line, all of a line as high as the
/// highest one.
class DetailStats extends StatelessWidget {
  /// Creates the numbers [stats], in a section that has what is at its right
  /// [besideGap] after it.
  const DetailStats({required this.stats, required this.besideGap, super.key});

  static const double _lineGap = 10;

  /// What is shown.
  final List<HeatStat> stats;

  /// From the end of the numbers to what is at the right of them.
  final double besideGap;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.snap(_lineGap),
      children: [
        for (var first = 0; first < stats.length; first += _inLine)
          IntrinsicHeight(
            child: _Line(stats: stats, first: first, besideGap: besideGap),
          ),
      ],
    );
  }
}

/// The numbers of one line, from the one at [first].
class _Line extends StatelessWidget {
  const _Line({
    required this.stats,
    required this.first,
    required this.besideGap,
  });

  final List<HeatStat> stats;
  final int first;
  final double besideGap;

  @override
  Widget build(BuildContext context) {
    return WholeColumns(
      shares: const [1, 1, 1],
      gap: _columnGap,
      children: [
        for (var index = first; index < first + _inLine; index++)
          if (index < stats.length)
            _Stat(
              key: ValueKey('stat:$index'),
              stat: stats[index],
              column: index - first,
              isLast: index == first + _inLine - 1 || index == stats.length - 1,
              besideGap: besideGap,
            )
          else
            const SizedBox.shrink(),
      ],
    );
  }
}

/// One number: its name over its value.
class _Stat extends StatelessWidget {
  const _Stat({
    required this.stat,
    required this.column,
    required this.isLast,
    required this.besideGap,
    super.key,
  });

  final HeatStat stat;
  final int column;

  /// Whether no other number comes after it in its line.
  final bool isLast;
  final double besideGap;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    final (:name, :value, :note) = stat;
    return Semantics(
      container: true,
      label: ['$name:', value, ?note].join(' '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            name,
            key: const ValueKey('name'),
            softWrap: false,
            // In a wide font it goes on a little into the gap. Today it takes
            // a second line.
            overflow: TextOverflow.visible,
            style: typography.small.copyWith(color: colors.fg2),
          ),
          // The last one has beside it what comes after the whole section, and
          // not the next number.
          StatValue(
            key: const ValueKey('value'),
            value: value,
            note: note,
            emptyColumns: isLast ? _inLine - 1 - column : 0,
            columnGap: _columnGap,
            besideGap: isLast ? besideGap : _columnGap,
          ),
        ],
      ),
    );
  }
}
