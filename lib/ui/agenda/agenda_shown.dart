import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/build_agenda_week.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';

/// What the agenda has on screen, all of the same moment.
typedef AgendaShown = ({
  AgendaWeek week,
  Day openDay,
  Day today,
  bool hasFailed,
});

/// What there is to show of the open week: the tasks, or no task when they
/// could not be read. Null while it does not come.
AgendaShown? arrivedAgenda(WidgetRef ref) {
  final openDay = ref.read(openDayProvider);
  return switch (ref.read(agendaProvider)) {
    // Asked in the middle of a change, it may still have the week before.
    AsyncData(value: final week)
        when week.days.first.day == openDay.weekStart =>
      (
        week: week,
        openDay: openDay,
        today: ref.read(todayProvider),
        hasFailed: false,
      ),
    AsyncError() => emptyAgenda(ref, hasFailed: true),
    _ => null,
  };
}

/// The open week without any task.
AgendaShown emptyAgenda(WidgetRef ref, {required bool hasFailed}) {
  final openDay = ref.read(openDayProvider);
  final today = ref.read(todayProvider);
  return (
    week: agendaWeek(const [], openDay: openDay, today: today),
    openDay: openDay,
    today: today,
    hasFailed: hasFailed,
  );
}
