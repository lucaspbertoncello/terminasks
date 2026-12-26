import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/agenda_shown.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';
import 'package:terminasks/ui/clock/now_provider.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// All that says where the hours are in what scrolls, where it ends and where
/// it opens. The hours of the block that is dragged are the ones [inHand].
typedef AgendaScene = ({
  AgendaWeek week,
  DaySpan? inHand,
  AgendaSize size,
  Day today,
  DateTime now,
  TerminalMetrics metrics,
});

/// The scene of now, with what is [shown].
AgendaScene agendaSceneOf(
  WidgetRef ref,
  AgendaShown shown,
  TerminalMetrics metrics,
) {
  final drag = ref.read(agendaDragProvider);
  return (
    week: shown.week,
    inHand: drag == null ? null : spanOfTimes(drag.times),
    size: ref.read(agendaSizeProvider),
    today: shown.today,
    now: ref.read(nowProvider),
    metrics: metrics,
  );
}
