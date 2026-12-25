import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/columns/card_list.dart';
import 'package:terminasks/ui/board/columns/column_heading.dart';
import 'package:terminasks/ui/board/columns/empty_column_note.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// A column of the board: its border, its heading over it and its cards.
///
/// The keyboard goes through all of its cards before the next column.
class BoardColumnPanel extends StatelessWidget {
  /// Creates the panel of [column].
  const BoardColumnPanel({
    required this.column,
    required this.emptyText,
    required this.cardBuilder,
    super.key,
  });

  // Inside the border.
  static const double _left = 12;
  static const double _top = 24;
  static const double _right = 4;
  static const double _bottom = 12;

  // How much higher the heading starts than the inside of the border.
  static const double _headingRise = 12;
  static const double _headingSide = 10;

  /// Its status and its tasks, from the top.
  final BoardColumn column;

  /// What it says without any task; null leaves it without a text.
  final String? emptyText;

  /// Draws the card of a task.
  final Widget Function(Task task) cardBuilder;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion) = TerminalTheme.of(
      context,
    );
    final reach = metrics.snap(CardList.reach);
    final side = metrics.hairline + metrics.snap(_headingSide);
    return FocusTraversalGroup(
      // A node of its own, or the screen reader would go from one heading to
      // the next.
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: Stack(
          key: ValueKey('column:${column.status.code}'),
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: AnimatedContainer(
                duration: motion.columnBorder,
                curve: motion.soft,
                padding: EdgeInsets.fromLTRB(
                  metrics.snap(_left),
                  metrics.snap(_top) - reach,
                  metrics.snap(_right),
                  metrics.snap(_bottom) - reach,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: colors.line2,
                    width: metrics.hairline,
                  ),
                  borderRadius: BorderRadius.circular(TerminalCorners.panel),
                ),
                child: switch (emptyText) {
                  _ when column.tasks.isNotEmpty => CardList(
                    cards: [for (final task in column.tasks) cardBuilder(task)],
                  ),
                  final text? => Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: EdgeInsets.only(top: reach),
                      child: EmptyColumnNote(text),
                    ),
                  ),
                  null => null,
                },
              ),
            ),
            Positioned(
              left: side,
              right: side,
              top: metrics.hairline - metrics.snap(_headingRise),
              child: ColumnHeading(
                status: column.status,
                count: column.tasks.length,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
