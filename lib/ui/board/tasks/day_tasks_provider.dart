import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/tasks/week_tasks_provider.dart';

/// Every task of the open day, in no order.
///
/// When the reading fails it is only the error, without the tasks read before.
final Provider<AsyncValue<List<Task>>> dayTasksProvider = Provider((ref) {
  final day = ref.watch(openDayProvider);
  return ref
      .watch(weekTasksProvider(day.weekStart))
      .whenData((tasks) => tasks.where((task) => task.day == day).toList());
});
