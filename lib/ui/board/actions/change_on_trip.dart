import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_position.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';

/// A task as it was and as it was saved.
typedef TaskChange = ({Task before, Task after});

/// How a rule leaves [task] on [today], or null when it refuses the change.
typedef TaskRule = Task? Function(Task task, Day today);

/// A changed [task] in the place that the person chose, or null when it goes on
/// top of its column.
typedef TaskPlace = Task? Function(Task task);

/// Changes the task with this [id] by [rule] and saves it where [place] says,
/// or else on top of its column. Its trip begins before that.
///
/// It runs whole inside the queue of writes: the task and the day are the ones
/// that the writes before left. Gives null when nothing is to be saved.
Future<TaskChange?> changeOnTrip(
  Ref ref,
  String id,
  TaskRule rule, {
  TaskPlace? place,
}) async {
  final tasks = ref.read(tasksRepositoryProvider);
  final today = ref.read(todayProvider);
  final before = await tasks.find(id);
  final changed = before == null ? null : rule(before, today);
  final placed = changed == null ? null : place?.call(changed);
  if (before == null || changed == null || (placed ?? changed) == before) {
    return null;
  }
  final after = placed ?? placeOnTop(changed, await tasks.ofDay(changed.day));
  await _saveOnTrip(ref, before, after);
  return (before: before, after: after);
}

/// Saves [after] in the place of [before], which begins its trip. A write that
/// is refused ends it.
Future<void> _saveOnTrip(Ref ref, Task before, Task after) async {
  final trips = ref.read(taskTripsProvider.notifier);
  final tasks = ref.read(tasksRepositoryProvider);
  final number = trips.start(after, before: before);
  try {
    await tasks.save(after);
  } on Object {
    trips.end(after.id, number);
    rethrow;
  }
}
