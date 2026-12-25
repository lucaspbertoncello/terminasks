import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/build_agenda_week.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/routines/routine_parts_provider.dart';
import 'package:terminasks/ui/board/tasks/week_tasks_provider.dart';

/// The agenda of the open week.
///
/// It is loading until the categories come too, as the board: without them,
/// every task would pass for one with no category. It waits for the parts of
/// the routines too, which the form needs, and for nothing else of them. A
/// failure is worth more than what was read before it.
final Provider<AsyncValue<AgendaWeek>> agendaProvider = Provider.autoDispose((
  ref,
) {
  final monday = ref.watch(openDayProvider.select((day) => day.weekStart));
  final today = ref.watch(todayProvider);
  final own = ref.watch(weekTasksProvider(monday));
  final late = _lateTasks(ref, monday: monday, today: today);
  final categories = ref.watch(categoriesProvider);
  // Whether they came or failed: a part that changes does not touch the agenda.
  final parts = ref.watch(
    routinePartsProvider.select((parts) => parts.whenData((_) => null)),
  );
  return switch ((own, late, categories, parts)) {
    (AsyncError(:final error, :final stackTrace), _, _, _) ||
    (_, AsyncError(:final error, :final stackTrace), _, _) ||
    (_, _, AsyncError(:final error, :final stackTrace), _) ||
    (
      _,
      _,
      _,
      AsyncError(:final error, :final stackTrace),
    ) => AsyncError(error, stackTrace),
    (
      AsyncData(value: final own),
      AsyncData(value: final late),
      AsyncData(),
      AsyncData(),
    ) =>
      AsyncData(agendaWeek([...own, ...late], openDay: monday, today: today)),
    _ => const AsyncLoading(),
  };
});

/// Where the late tasks are: they live in [today], and a week that is over
/// shows them where they come from. The other weeks show none, or have today.
AsyncValue<List<Task>> _lateTasks(
  Ref ref, {
  required Day monday,
  required Day today,
}) {
  final thisMonday = today.weekStart;
  return monday.isBefore(thisMonday)
      ? ref.watch(weekTasksProvider(thisMonday))
      : const AsyncData([]);
}
