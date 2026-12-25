import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/board/tasks/task_at_hand.dart';

/// The form of the task [taskId], or of a new one when it is null, as it opens
/// over the board or the agenda.
///
/// It reads the board only once: nothing that changes behind the form touches
/// what the person writes. Throws a [StateError] when the task is neither in
/// the open week nor in the one of today.
TaskFormState openTaskForm(Ref ref, String? taskId) {
  final openDay = ref.read(openDayProvider);
  final categories = ref.read(categoriesProvider).value ?? const [];
  if (taskId == null) {
    return TaskFormState.blank(day: openDay, category: categories.firstOrNull);
  }
  final task = taskAtHand(ref, taskId);
  if (task == null) {
    throw StateError('The task $taskId is not in the open week nor in today.');
  }
  final category = categories
      .where((category) => category.id == task.categoryId)
      .firstOrNull;
  return TaskFormState.of(task, category: category);
}
