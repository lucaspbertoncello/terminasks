import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/create_task.dart';
import 'package:terminasks/domain/tasks/edit_task.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_position.dart';
import 'package:terminasks/ui/board/actions/savable_draft.dart';
import 'package:terminasks/ui/board/actions/task_change.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';

/// Saves the new task that [draft] asks for, on top of its column, and gives it.
/// The new note that it asks for is born with it.
///
/// It runs inside the queue of writes.
Future<Task> saveNewTask(Ref ref, TaskDraft draft) async {
  // All of it before the wait: the app may go while the draft is checked.
  final tasks = ref.read(tasksRepositoryProvider);
  final newId = ref.read(newIdProvider);
  final today = ref.read(todayProvider);
  final asked = await savableDraft(ref, draft);
  final created = createTask(asked, id: newId(), today: today);
  if (created == null) {
    throw _untitled();
  }
  final task = placeOnTop(created, await tasks.ofDay(created.day));
  await tasks.add(task, note: asked.newNote);
  return task;
}

/// Saves the task with this [id] as [draft] says and gives it as it was and as it
/// is, or gives null when it is gone.
///
/// It runs inside the queue of writes.
Future<TaskChange?> saveEditedTask(Ref ref, String id, TaskDraft draft) async {
  final today = ref.read(todayProvider);
  final before = await ref.read(tasksRepositoryProvider).find(id);
  if (before == null) {
    return null;
  }
  return saveEdited(ref, before, draft, today: today);
}

/// Saves [before], a task as it is in the database, as [draft] says on the day
/// [today], and gives it as it was and as it is. The new note that it asks for is
/// born with it.
///
/// It runs inside the queue of writes.
Future<TaskChange> saveEdited(
  Ref ref,
  Task before,
  TaskDraft draft, {
  required Day today,
}) async {
  final asked = await savableDraft(ref, draft);
  final after = editTask(before, asked, today: today);
  if (after == null) {
    throw _untitled();
  }
  final tasks = ref.read(tasksRepositoryProvider);
  await tasks.save(after, note: asked.newNote);
  return (before: before, after: after);
}

// The form does not let it get here.
ArgumentError _untitled() => ArgumentError('A task needs a title.');
