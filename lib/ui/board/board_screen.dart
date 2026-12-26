import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/cursor_move.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/agenda/agenda_view.dart';
import 'package:terminasks/ui/board/columns/board_columns_view.dart';
import 'package:terminasks/ui/board/cursor/arriving_card_focus.dart';
import 'package:terminasks/ui/board/cursor/cursor_walk_provider.dart';
import 'package:terminasks/ui/board/filters/filter_bar_view.dart';
import 'package:terminasks/ui/board/hero/day_hero.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';
import 'package:terminasks/ui/heatmap/heatmap_view.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/views/view_entrance.dart';
import 'package:terminasks/ui/views/view_provider.dart';
import 'package:terminasks/ui/views/view_switcher_view.dart';

/// The open day: its date and its summary, the filters beside the switch of the
/// views and, below them, its columns, the agenda of its week or the heatmap of
/// its year.
class BoardScreen extends ConsumerStatefulWidget {
  /// Creates the screen, which fills what the bars of the window leave.
  const BoardScreen({super.key});

  @override
  ConsumerState<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends ConsumerState<BoardScreen> {
  static const double _filtersLeft = 16;

  // From the line of the filters to the switch of the views.
  static const double _switcherGap = 20;

  static const double _switcherRight = 16;

  // Whether the view changed since the app opened: the first one is there from
  // the start, and does not come in.
  bool _hasSwitched = false;

  @override
  void initState() {
    super.initState();
    ArrivingCardFocus(ref).start();
    ref.listenManual(viewProvider, (_, _) {
      _hasSwitched = true;
      _releaseFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final view = ref.watch(viewProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DayHero(),
        Padding(
          padding: EdgeInsets.only(
            left: metrics.snap(_filtersLeft),
            right: metrics.snap(_switcherRight),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: metrics.snap(_switcherGap),
            children: [
              // The line of the filters is only of the board: the other views do
              // not use its filter.
              Expanded(
                child: view == AppView.board
                    ? FilterBarView(
                        onLeaveSearch: () =>
                            ref.read(cursorWalkProvider).walk(CursorMove.down),
                      )
                    : const SizedBox.shrink(),
              ),
              const ViewSwitcherView(),
            ],
          ),
        ),
        Expanded(
          child: switch (view) {
            AppView.board => BoardColumnsView(entersInMotion: _hasSwitched),
            AppView.agenda => ViewEntrance(
              key: ValueKey(view),
              entersInMotion: _hasSwitched,
              child: const AgendaView(),
            ),
            AppView.heatmap => ViewEntrance(
              key: ValueKey(view),
              entersInMotion: _hasSwitched,
              child: const HeatmapView(),
            ),
          },
        ),
      ],
    );
  }

  /// Lets the focus go before what has it leaves with its view. The switch of
  /// the views stays, and Tab goes on from it.
  void _releaseFocus() {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused?.findAncestorWidgetOfExactType<ViewSwitcherView>() == null) {
      releaseFocus(FocusScope.of(context, createDependency: false));
    }
  }
}
