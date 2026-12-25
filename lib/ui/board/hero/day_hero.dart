import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/hero/day_clock.dart';
import 'package:terminasks/ui/board/hero/day_date.dart';
import 'package:terminasks/ui/board/hero/day_summary.dart';
import 'package:terminasks/ui/board/tasks/day_progress_provider.dart';
import 'package:terminasks/ui/clock/second_provider.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The top of the board: the open day, large, and what it adds up to.
class DayHero extends ConsumerWidget {
  /// Creates the top, with the room it keeps around it.
  const DayHero({super.key});

  // Of the date, whose own ground goes 4 px out of its letters.
  static const double _left = 12;
  static const double _dateTop = 18;
  static const double _dateInset = 4;

  // From the letters of the date to the summary, in characters.
  static const double _summaryGap = 5;
  static const double _summaryTop = 22;
  static const double _bottom = 22;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = TerminalTheme.of(context).metrics;
    return Padding(
      padding: EdgeInsets.only(
        left: metrics.snap(_left),
        bottom: metrics.snap(_bottom),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: metrics.snap(_dateTop)),
            child: DayDate(
              day: ref.watch(openDayProvider),
              today: ref.watch(todayProvider),
              clock: const _Clock(),
              // There is no calendar to open yet.
              onPressed: null,
            ),
          ),
          SizedBox(
            width:
                metrics.snap(_summaryGap * metrics.bodyCharacter) -
                metrics.snap(_dateInset),
          ),
          Padding(
            padding: EdgeInsets.only(top: metrics.snap(_summaryTop)),
            child: const _Summary(),
          ),
        ],
      ),
    );
  }
}

/// The clock alone hears each second.
class _Clock extends ConsumerWidget {
  const _Clock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DayClock(now: ref.watch(secondProvider));
  }
}

class _Summary extends ConsumerWidget {
  const _Summary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Resumo do dia',
      child: DaySummary(progress: ref.watch(dayProgressProvider)),
    );
  }
}
