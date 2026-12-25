import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/columns/board_columns_view.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/filters/filter_bar_view.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/hero/day_hero.dart';
import 'package:terminasks/ui/board/selection/selected_card_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The open day: its date and its summary, the filters and the columns.
class BoardScreen extends ConsumerStatefulWidget {
  /// Creates the screen, which fills what the bars of the window leave.
  const BoardScreen({super.key});

  @override
  ConsumerState<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends ConsumerState<BoardScreen> {
  static const double _filtersLeft = 16;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DayHero(),
        Padding(
          // None at the right: the line is cut at the side of the window.
          padding: EdgeInsets.only(left: metrics.snap(_filtersLeft)),
          child: FilterBarView(onLeaveSearch: _goToFirstCard),
        ),
        const Expanded(child: BoardColumnsView()),
      ],
    );
  }

  /// Selects the first card of the board and gives it the focus, unless one is
  /// already selected.
  void _goToFirstCard() {
    if (ref.read(selectedCardProvider) != null) {
      return;
    }
    final columns = ref.read(boardProvider).value?.columns ?? const [];
    final first = columns.expand((column) => column.tasks).firstOrNull;
    if (first == null) {
      return;
    }
    ref.read(selectedTaskProvider.notifier).select(first.id);
    final focus = ref.read(cardFocusProvider(first.id));
    if (focus.parent != null) {
      focus.requestFocus();
    }
  }
}
