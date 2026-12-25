import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/board_column_panel.dart';
import 'package:terminasks/ui/board/columns/column_widths.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The columns of the board, side by side. They fill their room, and scroll
/// sideways when it is too short for them.
class BoardColumns extends StatelessWidget {
  /// Creates the board with [columns].
  const BoardColumns({
    required this.columns,
    required this.emptyText,
    required this.cardBuilder,
    super.key,
  });

  // Around the columns.
  static const double _side = 16;
  static const double _top = 26;
  static const double _bottom = 32;

  // The widest column whose cards have only the arrow on their button.
  static const double _narrow = 356;

  /// What each column has, from left to right.
  final List<BoardColumn> columns;

  /// What a column says when it is empty; null leaves it without a text, as
  /// while it loads.
  final String? Function(TaskStatus status) emptyText;

  /// Draws the card of a task. Its key keeps its state when others come and go.
  final Widget Function(Task task, {required bool isNarrow}) cardBuilder;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final padding = EdgeInsets.fromLTRB(
      metrics.snap(_side),
      metrics.snap(_top),
      metrics.snap(_side),
      metrics.snap(_bottom),
    );
    return LayoutBuilder(
      key: const ValueKey('board'),
      builder: (_, room) {
        final available = room.maxWidth - padding.horizontal;
        final count = columns.length;
        // Whatever the scrollbar takes from the cards, as in today's app.
        final isNarrow =
            columnWidth(available: available, count: count) <= _narrow;
        final places = columnPlaces(
          available: available,
          count: count,
          metrics: metrics,
        );
        return TerminalScrollArea(
          axis: Axis.horizontal,
          padding: padding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, column) in columns.indexed) ...[
                if (index > 0)
                  SizedBox(width: places[index].left - places[index - 1].right),
                SizedBox(
                  // Another column may come before it or leave.
                  key: ValueKey(column.status),
                  width: places[index].right - places[index].left,
                  child: BoardColumnPanel(
                    column: column,
                    emptyText: emptyText(column.status),
                    cardBuilder: (task) =>
                        cardBuilder(task, isNarrow: isNarrow),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
