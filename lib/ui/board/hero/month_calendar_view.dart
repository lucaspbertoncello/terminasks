import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/day_marks.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/focus/date_focus_provider.dart';
import 'package:terminasks/ui/board/hero/month_calendar.dart';
import 'package:terminasks/ui/board/hero/month_marks_provider.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';

/// The [MonthCalendar] on the screen: it starts on the month of the open day,
/// with the focus on that day, and reads the dots of the month it shows.
class MonthCalendarView extends ConsumerStatefulWidget {
  /// Creates the calendar, which closes its layer when a day is chosen.
  const MonthCalendarView({super.key});

  @override
  ConsumerState<MonthCalendarView> createState() => _MonthCalendarViewState();
}

class _MonthCalendarViewState extends ConsumerState<MonthCalendarView> {
  final FocusNode _dayFocus = FocusNode();

  // The month that shows, by its first day.
  late Day _month;

  @override
  void initState() {
    super.initState();
    // Read once: the calendar closes when the day changes.
    _month = ref.read(openDayProvider).monthStart;
    // Its cell is on the screen only after this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _dayFocus.parent != null) {
        _dayFocus.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _dayFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // No dots while they load, nor when the reading fails.
    final marks = ref
        .watch(monthMarksProvider(_month))
        .maybeWhen(
          data: (marks) => marks,
          orElse: () => const <Day, DayMark>{},
        );
    return MonthCalendar(
      month: _month,
      openDay: ref.watch(openDayProvider),
      today: ref.watch(todayProvider),
      marks: marks,
      dayFocus: _dayFocus,
      onMonth: (month) => setState(() => _month = month),
      onOpen: _open,
    );
  }

  void _open(Day day) {
    ref.read(openLayerProvider.notifier).close();
    ref.read(openDayProvider.notifier).open(day);
    giveFocus(ref.read(dateFocusProvider));
  }
}
