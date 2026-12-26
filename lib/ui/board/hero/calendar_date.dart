import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/focus/date_focus_provider.dart';
import 'package:terminasks/ui/board/hero/day_date.dart';
import 'package:terminasks/ui/board/hero/month_calendar_view.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/shared/popover/popover.dart';
import 'package:terminasks/ui/shared/popover/popover_close.dart';
import 'package:terminasks/ui/shared/popover/popover_entrance.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The date of the open day, which opens the calendar that hangs from it and
/// closes it again. Any other change of day closes it too.
class CalendarDate extends ConsumerWidget {
  /// Creates the date, with [clock] under its month.
  const CalendarDate({required this.clock, super.key});

  // From the box of the date to the calendar, below and inside its left side.
  static const double _gap = 4;

  // How the calendar arrives: from how far above, and how small.
  static const double _way = 6;
  static const double _scale = 0.98;

  /// What goes under the month.
  final Widget clock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOpen = ref.watch(openLayerProvider) is MonthCalendarLayer;
    ref.listen(openDayProvider, (_, _) => _close(ref));
    final motion = TerminalTheme.of(context).motion;
    // Its own group: Tab goes through all of the calendar, which hangs over the
    // cards, right after the date.
    return FocusTraversalGroup(
      child: Popover(
        isOpen: isOpen,
        // Unlike the other lists, it stays when the window changes its size.
        onClose: (reason) {
          switch (reason) {
            case PopoverClose.escape:
              _closeToDate(ref);
            case PopoverClose.outside:
              // The focus goes where the person pressed.
              _close(ref);
            case PopoverClose.resize:
              break;
          }
        },
        gap: _gap,
        indent: _gap,
        padding: EdgeInsets.zero,
        entrance: PopoverEntrance(
          time: motion.calendarIn,
          way: _way,
          scale: _scale,
        ),
        panelKey: const ValueKey('calendar'),
        builder: (_) => const MonthCalendarView(),
        child: DayDate(
          day: ref.watch(openDayProvider),
          today: ref.watch(todayProvider),
          clock: clock,
          isExpanded: isOpen,
          focusNode: ref.watch(dateFocusProvider),
          onPressed: () => isOpen
              ? _closeToDate(ref)
              : ref
                    .read(openLayerProvider.notifier)
                    .open(const MonthCalendarLayer()),
        ),
      ),
    );
  }

  void _closeToDate(WidgetRef ref) {
    _close(ref);
    giveFocus(ref.read(dateFocusProvider));
  }

  /// Closes the calendar, and no other layer.
  void _close(WidgetRef ref) {
    if (ref.read(openLayerProvider) is MonthCalendarLayer) {
      ref.read(openLayerProvider.notifier).close();
    }
  }
}
