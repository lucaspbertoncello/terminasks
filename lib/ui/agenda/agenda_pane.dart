import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/agenda/agenda_day.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/agenda_week_text.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/agenda_body.dart';
import 'package:terminasks/ui/agenda/agenda_tools.dart';
import 'package:terminasks/ui/agenda/resize/size_drag.dart';
import 'package:terminasks/ui/shared/focus/focus_place.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The week open in hours: the bar on top and, below it, what scrolls, with the
/// header of the days always in sight. It takes the size that it is given.
class AgendaPane extends StatelessWidget {
  /// Creates the agenda of [week].
  const AgendaPane({
    required this.week,
    required this.openDay,
    required this.today,
    required this.now,
    required this.size,
    required this.hasFailed,
    required this.controller,
    required this.onTouched,
    required this.onOpenDay,
    required this.onRestore,
    required this.onHourHeight,
    required this.onDayWidths,
    required this.onResizeStart,
    required this.onResizeEnd,
    required this.blockBuilder,
    required this.chipBuilder,
    this.isSizing = false,
    this.overDays,
    super.key,
  });

  /// What the agenda shows.
  final AgendaWeek week;

  /// The day that is marked as open.
  final Day openDay;

  /// The day of the star and of the line of now.
  final Day today;

  /// The moment of the line of now.
  final DateTime now;

  /// How big the hours and the days are.
  final AgendaSize size;

  /// Whether the reading of the tasks failed: the bar says so.
  final bool hasFailed;

  /// Who scrolls what is below the bar.
  final ScrollController controller;

  /// What the wheel, a press or two fingers in what scrolls, with its header
  /// and its bar, do besides what they do.
  final VoidCallback onTouched;

  /// What a press on a day of the header does.
  final ValueChanged<Day> onOpenDay;

  /// What restores the standard size.
  final VoidCallback onRestore;

  /// What dragging the hours does, with the pixels that each one should have.
  final ValueChanged<double> onHourHeight;

  /// What dragging the border of a day does, with the pixels of the seven.
  final ValueChanged<List<double>> onDayWidths;

  /// What the start of either drag does.
  final SizeDragStart onResizeStart;

  /// What its end does.
  final SizeDragEnd onResizeEnd;

  /// Draws a block, which fills the frame that it gets.
  final Widget Function(AgendaBlock block) blockBuilder;

  /// Draws a chip of a strip, which fills the box that it gets.
  final Widget Function(AgendaChip chip, {required bool isLate}) chipBuilder;

  /// Whether either drag is under way: nothing under the mouse lights up nor
  /// shows its tooltip.
  final bool isSizing;

  /// What goes over the strips and the hours, as wide as both, and scrolls with
  /// them. It says its own height: what scrolls ends where it does, when that is
  /// below the hours.
  final Widget? overDays;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Agenda',
      child: Container(
        key: const ValueKey('agenda'),
        decoration: BoxDecoration(
          border: Border.all(color: colors.line2, width: metrics.hairline),
          borderRadius: BorderRadius.circular(TerminalCorners.panel),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            TerminalCorners.panel - metrics.hairline,
          ),
          child: FocusTraversalGroup(
            policy: OrderedTraversalPolicy(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FocusPlace(
                  0,
                  child: AgendaTools(
                    weekText: agendaWeekText(openDay),
                    hasFailed: hasFailed,
                    onRestore: size == AgendaSize.standard ? null : onRestore,
                  ),
                ),
                _Scrolled(pane: this),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// What is below the bar: it tells when it is touched, and takes the room left.
class _Scrolled extends StatelessWidget {
  const _Scrolled({required this.pane});

  final AgendaPane pane;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => pane.onTouched(),
        onPointerPanZoomStart: (_) => pane.onTouched(),
        onPointerSignal: (event) {
          if (event is PointerScrollEvent) {
            pane.onTouched();
          }
        },
        child: FocusPlace(
          1,
          child: AgendaBody(
            week: pane.week,
            openDay: pane.openDay,
            today: pane.today,
            now: pane.now,
            size: pane.size,
            controller: pane.controller,
            onOpenDay: pane.onOpenDay,
            onHourHeight: pane.onHourHeight,
            onDayWidths: pane.onDayWidths,
            onResizeStart: pane.onResizeStart,
            onResizeEnd: pane.onResizeEnd,
            blockBuilder: pane.blockBuilder,
            chipBuilder: pane.chipBuilder,
            isSizing: pane.isSizing,
            overDays: pane.overDays,
          ),
        ),
      ),
    );
  }
}
