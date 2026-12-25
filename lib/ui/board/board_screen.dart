import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/cursor_move.dart';
import 'package:terminasks/ui/board/columns/board_columns_view.dart';
import 'package:terminasks/ui/board/cursor/cursor_walk_provider.dart';
import 'package:terminasks/ui/board/filters/filter_bar_view.dart';
import 'package:terminasks/ui/board/hero/day_hero.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The open day: its date and its summary, the filters and the columns.
class BoardScreen extends ConsumerWidget {
  /// Creates the screen, which fills what the bars of the window leave.
  const BoardScreen({super.key});

  static const double _filtersLeft = 16;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = TerminalTheme.of(context).metrics;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DayHero(),
        Padding(
          // None at the right: the line is cut at the side of the window.
          padding: EdgeInsets.only(left: metrics.snap(_filtersLeft)),
          child: FilterBarView(
            onLeaveSearch: () =>
                ref.read(cursorWalkProvider).walk(CursorMove.down),
          ),
        ),
        const Expanded(child: BoardColumnsView()),
      ],
    );
  }
}
