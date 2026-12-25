import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/routines/part_of.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/board/routines/routine_parts_provider.dart';
import 'package:terminasks/ui/board/tasks/week_tasks_provider.dart';

/// The form of the task [taskId], or of a new one when it is null, as it opens
/// over the board.
///
/// It reads the board only once: nothing that changes behind the form touches
/// what the person writes. Throws a [StateError] when the task is not in the
/// open week, and when it is of a routine whose parts did not come yet.
TaskFormState openTaskForm(Ref ref, String? taskId) {
  final openDay = ref.read(openDayProvider);
  final categories = ref.read(categoriesProvider).value ?? const [];
  if (taskId == null) {
    return TaskFormState.blank(day: openDay, category: categories.firstOrNull);
  }
  final week = ref.read(weekTasksProvider(openDay.weekStart)).value;
  final task = week?.where((task) => task.id == taskId).firstOrNull;
  if (task == null) {
    throw StateError('The task $taskId is not in the open week.');
  }
  final category = categories
      .where((category) => category.id == task.categoryId)
      .firstOrNull;
  return TaskFormState.of(
    task,
    category: category,
    repetition: _repetitionOf(ref, task),
  );
}

/// How the routine of [task] repeats on its day; null when [task] is an ordinary
/// one, or when the routine has no part left.
Repetition? _repetitionOf(Ref ref, Task task) {
  final routineId = task.routineId;
  if (routineId == null) {
    return null;
  }
  final parts = ref.read(routinePartsProvider).value;
  if (parts == null) {
    throw StateError('The parts of the routines did not come yet.');
  }
  final part = partOf(parts, routineId, task.day);
  return part == null ? null : Repetition.of(part.content.weekdays);
}
