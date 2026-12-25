import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/cursor_move.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/agenda/agenda_view.dart';
import 'package:terminasks/ui/board/columns/board_columns_view.dart';
import 'package:terminasks/ui/board/cursor/cursor_walk_provider.dart';
import 'package:terminasks/ui/board/filters/filter_bar_view.dart';
import 'package:terminasks/ui/board/hero/day_hero.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/views/view_provider.dart';

/// The open day: its date and its summary, the filters and, below them, its
/// columns or the agenda of its week.
class BoardScreen extends ConsumerStatefulWidget {
  /// Creates the screen, which fills what the bars of the window leave.
  const BoardScreen({super.key});

  @override
  ConsumerState<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends ConsumerState<BoardScreen> {
  static const double _filtersLeft = 16;

  // Whether the view changed since the app opened: the first one is there from
  // the start, and does not come in.
  bool _hasSwitched = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(viewProvider, (_, _) => _hasSwitched = true);
  }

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
          child: FilterBarView(
            onLeaveSearch: () =>
                ref.read(cursorWalkProvider).walk(CursorMove.down),
          ),
        ),
        Expanded(
          child: switch (ref.watch(viewProvider)) {
            AppView.board => const BoardColumnsView(),
            AppView.agenda => AgendaView(entersInMotion: _hasSwitched),
          },
        ),
      ],
    );
  }
}
