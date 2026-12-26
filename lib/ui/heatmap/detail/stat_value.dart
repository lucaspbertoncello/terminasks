import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/heatmap/detail/render_stat_value.dart';
import 'package:terminasks/ui/shared/whole_center/whole_middle.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The value of a number of the summary, with its small text beside it, on the
/// same row of letters, or below it when it would end too close to what is at
/// the right.
///
/// It is as wide as its column, and the small text may go on past it.
class StatValue extends StatelessWidget {
  /// Creates the [value] with the small text [note], in a column that has
  /// [emptyColumns] after it in its line, [columnGap] apart, and then
  /// [besideGap] up to what is at the right.
  const StatValue({
    required this.value,
    required this.note,
    required this.emptyColumns,
    required this.columnGap,
    required this.besideGap,
    super.key,
  });

  /// The number.
  final String value;

  /// The small text, or null when there is none.
  final String? note;

  /// How many columns of its line are empty after this one.
  final int emptyColumns;

  /// What stays between two columns.
  final double columnGap;

  /// From the end of the last column to what is at the right.
  final double besideGap;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    final note = this.note;
    return _ValueAndNote(
      emptyColumns: emptyColumns,
      columnGap: columnGap,
      besideGap: besideGap,
      children: [
        Text(
          value,
          softWrap: false,
          style: typography.figure.copyWith(color: colors.fg),
        ),
        if (note != null)
          // In the middle of its box: 24 px high beside the value, 20 below.
          WholeMiddle(
            key: const ValueKey('note'),
            child: Text(
              note,
              softWrap: false,
              // Below, it may be wider than the column, as today.
              overflow: TextOverflow.visible,
              style: typography.small.copyWith(color: colors.fg3),
            ),
          ),
      ],
    );
  }
}

class _ValueAndNote extends MultiChildRenderObjectWidget {
  const _ValueAndNote({
    required this.emptyColumns,
    required this.columnGap,
    required this.besideGap,
    required super.children,
  });

  final int emptyColumns;
  final double columnGap;
  final double besideGap;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return RenderStatValue(
      TerminalTheme.of(context).metrics,
      emptyColumns: emptyColumns,
      columnGap: columnGap,
      besideGap: besideGap,
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as RenderStatValue).update(
      TerminalTheme.of(context).metrics,
      emptyColumns: emptyColumns,
      columnGap: columnGap,
      besideGap: besideGap,
    );
  }
}
