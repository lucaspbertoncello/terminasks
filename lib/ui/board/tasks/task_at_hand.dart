import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/tasks/week_tasks_provider.dart';

/// The task with this [id] among the ones that the person may be seeing, or
/// null when it is not there.
///
/// They are the ones of the open week and, after them, the ones of the week of
/// today: a late task lives in today, and a week that is over shows it where it
/// comes from.
Task? taskAtHand(Ref ref, String id) {
  return _taskOf(ref, id, ref.read(openDayProvider)) ??
      _taskOf(ref, id, ref.read(todayProvider));
}

Task? _taskOf(Ref ref, String id, Day day) {
  final week = ref.read(weekTasksProvider(day.weekStart)).value;
  return week?.where((task) => task.id == id).firstOrNull;
}
