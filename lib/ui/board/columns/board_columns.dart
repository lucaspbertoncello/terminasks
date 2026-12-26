import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/board_column_panel.dart';
import 'package:terminasks/ui/board/columns/board_scrolls.dart';
import 'package:terminasks/ui/board/columns/column_widths.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The columns of the board, side by side. They fill their room, and scroll
/// sideways when it is too short for them.
class BoardColumns extends StatelessWidget {
  /// Creates the board with [columns].
  const BoardColumns({
    required this.columns,
    required this.emptyText,
    required this.cardBuilder,
    this.dressNote,
    this.above,
    this.dimmed,
    this.scrolls,
    super.key,
  });

  // Around the columns.
  static const double _side = 16;
  static const double _top = 26;
  static const double _bottom = 32;

  /// What each column has, from left to right.
  final List<BoardColumn> columns;

  /// What a column says when it is empty; null leaves it without a text, as
  /// while it loads.
  final String? Function(TaskStatus status) emptyText;

  /// Draws the card of a task. Its key keeps its state when others come and go.
  final Widget Function(Task task, {required bool isNarrow}) cardBuilder;

  /// Moves what the empty column of a status says; null leaves it still.
  final Widget Function(TaskStatus status, Widget note)? dressNote;

  /// Drawn over the columns, from the first to the last one. It goes sideways
  /// with them, and no list cuts it.
  final Widget? above;

  /// The column that does not take the card that is dragged, when there is one.
  final TaskStatus? dimmed;

  /// Who else scrolls the board and its columns, when somebody does.
  final BoardScrolls? scrolls;

  /// What the columns of a board of [width] divide.
  static double availableIn(double width, TerminalMetrics metrics) {
    return width - 2 * metrics.snap(_side);
  }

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
      builder: (_, room) => TerminalScrollArea(
        axis: Axis.horizontal,
        controller: scrolls?.board,
        padding: padding,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            _ColumnRow(this, available: availableIn(room.maxWidth, metrics)),
            if (above case final above?) Positioned.fill(child: above),
          ],
        ),
      ),
    );
  }
}

/// The columns of [board] when they divide [available].
class _ColumnRow extends StatelessWidget {
  const _ColumnRow(this.board, {required this.available});

  final BoardColumns board;
  final double available;

  @override
  Widget build(BuildContext context) {
    final BoardColumns(:columns, :emptyText, :cardBuilder, :dressNote) = board;
    final count = columns.length;
    final isNarrow = hasNarrowCards(available: available, count: count);
    final places = columnPlaces(
      available: available,
      count: count,
      metrics: TerminalTheme.of(context).metrics,
    );
    return Row(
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
              cardBuilder: (task) => cardBuilder(task, isNarrow: isNarrow),
              dressNote: (note) => dressNote?.call(column.status, note) ?? note,
              isDimmed: column.status == board.dimmed,
              controller: board.scrolls?.listOf(column.status),
            ),
          ),
        ],
      ],
    );
  }
}
