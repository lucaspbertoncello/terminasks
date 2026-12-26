import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/actions/routine_actions.dart';
import 'package:terminasks/ui/board/actions/routine_actions_provider.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/form/task_form_requests.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// Does what [request] asks of the database for [form], and tells it. Gives null
/// when it was done, and otherwise why not.
///
/// Throws a [StateError] when there is nothing to delete, or no routine to
/// change on a single day or to stop, and when a single day is asked for in the
/// form of a whole routine.
Future<WriteFailure?> writeTaskForm(
  Ref ref,
  TaskFormRequest request,
  TaskFormState form,
) {
  final routines = ref.read(routineActionsProvider);
  return switch ((request, form.task)) {
    (_, Task(:final routineId?)) when form.isWholeRoutine => _writeWhole(
      routines,
      request,
      form,
      routineId,
    ),
    (TaskFormRequest.save, final task) => _save(ref, form, task),
    (TaskFormRequest.delete, final task?) => _delete(ref, task),
    (TaskFormRequest.saveOnlyThisDay, Task(:final id, isRoutine: true)) =>
      routines.saveOnlyThisDay(id, form.draft),
    (TaskFormRequest.stopRepeating, Task(:final id, isRoutine: true)) =>
      routines.stop(id),
    _ => throw StateError('This form has nothing to ${request.name}.'),
  };
}

/// Makes heard that the title is missing, which only the form shows: no message
/// of the status bar plays it.
void tellMissingTitle(Ref ref) => ref.read(playSoundProvider)(AppSound.error);

/// Tells [why] the database refused what the form asked, when the form itself
/// shows it. On the status bar, the message would be heard by itself.
void tellRefusal(Ref ref, String why) {
  ref.read(playSoundProvider)(AppSound.error);
  ref.read(announceProvider)(why);
}

/// Does what [request] asks for the whole of the routine [routineId].
Future<WriteFailure?> _writeWhole(
  RoutineActions routines,
  TaskFormRequest request,
  TaskFormState form,
  String routineId,
) {
  return switch (request) {
    TaskFormRequest.save => routines.saveWhole(
      routineId,
      form.draft,
      form.repetition.weekdays,
    ),
    TaskFormRequest.stopRepeating => routines.stopWhole(routineId),
    TaskFormRequest.saveOnlyThisDay || TaskFormRequest.delete =>
      throw StateError('A whole routine has nothing to ${request.name}.'),
  };
}

Future<WriteFailure?> _save(Ref ref, TaskFormState form, Task? task) {
  final tasks = ref.read(taskActionsProvider);
  final routines = ref.read(routineActionsProvider);
  final draft = form.draft;
  final weekdays = form.repetition.weekdays;
  if (task != null && task.isRoutine) {
    return routines.saveAll(task.id, draft, weekdays);
  }
  return switch ((task?.id, weekdays)) {
    (null, null) => tasks.create(draft),
    (null, final days?) => routines.create(draft, days),
    (final id?, null) => tasks.edit(id, draft),
    (final id?, final days?) => routines.repeat(id, draft, days),
  };
}

/// Deletes [task], the one of a routine only from its day.
Future<WriteFailure?> _delete(Ref ref, Task task) async {
  // The form may be let go before the write ends.
  final toasts = ref.read(toastProvider.notifier);
  final failure = await ref.read(taskActionsProvider).remove(task.id);
  if (failure == null) {
    toasts.show(deletedNotice(task));
  }
  return failure;
}
