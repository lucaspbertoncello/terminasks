import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/columns/card_list.dart';
import 'package:terminasks/ui/board/columns/column_heading.dart';
import 'package:terminasks/ui/board/columns/empty_column_note.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';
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
    required this.dressNote,
    this.isDimmed = false,
    this.controller,
    super.key,
  });

  // How much of it is seen when it is dimmed.
  static const double _dimmed = 0.4;

  /// Its status and its tasks, from the top.
  final BoardColumn column;

  /// What it says without any task; null leaves it without a text.
  final String? emptyText;

  /// Draws the card of a task.
  final Widget Function(Task task) cardBuilder;

  /// Moves what it says without any task.
  final Widget Function(Widget note) dressNote;

  /// Whether it does not take the card that is dragged.
  final bool isDimmed;

  /// Who else scrolls its cards, when somebody does.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final motion = TerminalTheme.of(context).motion;
    return FocusTraversalGroup(
      // A node of its own, or the screen reader would go from one heading to
      // the next.
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: MotionPlace(
          name: placeOfColumn(column.status),
          child: AnimatedOpacity(
            opacity: isDimmed ? _dimmed : 1,
            duration: motion.dimColumn,
            curve: motion.soft,
            child: _ColumnBox(this),
          ),
        ),
      ),
    );
  }
}

/// The border of a [panel], with its heading over it and its cards inside.
class _ColumnBox extends StatelessWidget {
  const _ColumnBox(this.panel);

  // Inside the border.
  static const double _left = 12;
  static const double _top = 24;
  static const double _right = 4;
  static const double _bottom = 12;

  // How much higher the heading starts than the inside of the border.
  static const double _headingRise = 12;
  static const double _headingSide = 10;

  final BoardColumnPanel panel;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion) = TerminalTheme.of(
      context,
    );
    final (:status, :tasks) = panel.column;
    final reach = metrics.snap(CardList.reach);
    final side = metrics.hairline + metrics.snap(_headingSide);
    return Stack(
      key: ValueKey('column:${status.code}'),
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
              border: Border.all(color: colors.line2, width: metrics.hairline),
              borderRadius: BorderRadius.circular(TerminalCorners.panel),
            ),
            child: MotionPlace(
              name: placeOfList(status),
              child: _ColumnContent(panel),
            ),
          ),
        ),
        Positioned(
          left: side,
          right: side,
          top: metrics.hairline - metrics.snap(_headingRise),
          child: ColumnHeading(status: status, count: tasks.length),
        ),
      ],
    );
  }
}

/// The cards of a [panel], or what it says without any.
class _ColumnContent extends StatelessWidget {
  const _ColumnContent(this.panel);

  final BoardColumnPanel panel;

  @override
  Widget build(BuildContext context) {
    final BoardColumnPanel(:column, :emptyText, :cardBuilder) = panel;
    if (column.tasks.isNotEmpty) {
      // A card that comes from beside or from above is seen only in here.
      return ClipRect(
        child: CardList(
          controller: panel.controller,
          cards: [for (final task in column.tasks) cardBuilder(task)],
        ),
      );
    }
    if (emptyText == null) {
      return const SizedBox.shrink();
    }
    final reach = TerminalTheme.of(context).metrics.snap(CardList.reach);
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: EdgeInsets.only(top: reach),
        child: panel.dressNote(EmptyColumnNote(emptyText)),
      ),
    );
  }
}
