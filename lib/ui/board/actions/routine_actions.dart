import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/routines/routines_repository_provider.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/create_routine.dart';
import 'package:terminasks/domain/routines/change/cut_parts.dart';
import 'package:terminasks/domain/routines/change/repeat_task.dart';
import 'package:terminasks/domain/routines/change/stop_routine.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/edit_task.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/ui/board/actions/change_sounds.dart';
import 'package:terminasks/ui/board/actions/draft_note.dart';
import 'package:terminasks/ui/board/actions/routine_saver.dart';
import 'package:terminasks/ui/board/actions/whole_routine_actions.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

/// Does what the person asks of a routine, and tells what happened.
///
/// Each action runs whole inside the queue: the task, the parts and the day it
/// is are the ones that the writes before left. It gives null when it was saved
/// or when the task is gone, and otherwise why it was not saved, which is for
/// who asked to show.
class RoutineActions {
  /// Creates the actions over the providers of the app.
  const RoutineActions(this._ref);

  static const Duration _oneDayTime = Duration(milliseconds: 1600);

  final Ref _ref;

  RoutineSaver get _saver => RoutineSaver(_ref);

  WholeRoutineActions get _whole => WholeRoutineActions(_ref);

  /// Creates the routine that [draft] asks for on [weekdays].
  Future<WriteFailure?> create(TaskDraft draft, Weekdays weekdays) {
    return _saver.saveAndTell(() async {
      final asked = await withNoteThatIsThere(_ref, draft);
      final created = createRoutine(
        asked,
        weekdays,
        routineId: _newId(),
        partId: _newId(),
        today: _ref.read(todayProvider),
      );
      return _saver.apply(
        created,
        sounds: savedSounds(before: null, after: draft.priority),
        note: asked.newNote,
      );
    });
  }

  /// Makes a routine on [weekdays] from the ordinary task [taskId], with what
  /// [draft] says.
  Future<WriteFailure?> repeat(
    String taskId,
    TaskDraft draft,
    Weekdays weekdays,
  ) {
    return _changeTask(taskId, (task, today) async {
      final asked = await withNoteThatIsThere(_ref, draft);
      final repeated = repeatTask(
        task,
        asked,
        weekdays,
        routineId: _newId(),
        partId: _newId(),
        today: today,
      );
      return _saver.apply(
        repeated,
        sounds: _soundsOf(task, draft),
        note: asked.newNote,
      );
    });
  }

  /// Changes the routine of the task [taskId] to what [draft] says and to
  /// [weekdays], from the day of that task on; without them, ends it.
  ///
  /// When the routine is over by then, only that day changes.
  Future<WriteFailure?> saveAll(
    String taskId,
    TaskDraft draft,
    Weekdays? weekdays,
  ) {
    return _changeTask(taskId, (open, today) async {
      final parts = await _partsOf(open);
      if (!routineGoesOn(parts, cut: routineCut(open.day, today: today))) {
        return _saveDay(open, draft, today);
      }
      final asked = await withNoteThatIsThere(_ref, draft);
      return _saver.change(
        open,
        asked,
        weekdays,
        parts: parts,
        today: today,
        before: open.priority,
      );
    });
  }

  /// Changes the task [taskId] of a routine to what [draft] says, and leaves
  /// the other days as they are.
  Future<WriteFailure?> saveOnlyThisDay(String taskId, TaskDraft draft) {
    return _changeTask(taskId, (open, today) => _saveDay(open, draft, today));
  }

  /// Stops the routine of the task [taskId], from the day of that task on.
  Future<WriteFailure?> stop(String taskId) {
    return _changeTask(taskId, (open, today) async {
      final parts = await _partsOf(open);
      return _saver.apply(
        stopRoutine(open, parts: parts, today: today),
        sounds: const [AppSound.delete],
      );
    });
  }

  /// Changes the whole routine [routineId] to what [draft] says and to
  /// [weekdays], from today on or, before it starts, from its first day on;
  /// without them, ends it. The day of [draft] does not count.
  ///
  /// Unlike [saveAll], it asks nothing of the day of today, which may have been
  /// deleted from the board. A routine that is over or gone stays so, and
  /// nothing is told.
  Future<WriteFailure?> saveWhole(
    String routineId,
    TaskDraft draft,
    Weekdays? weekdays,
  ) => _whole.save(routineId, draft, weekdays);

  /// Stops the whole routine [routineId], from the same day on as [saveWhole].
  Future<WriteFailure?> stopWhole(String routineId) => _whole.stop(routineId);

  /// Does the same as [stopWhole], for the list of the routines. Gives false
  /// when the database refused it, and the status bar says why.
  Future<bool> stopFromList(String routineId) => _whole.stopFromList(routineId);

  /// Saves by [change], given the task [id] as it is and the day it is. When
  /// the task is gone, nothing is saved and nothing is told.
  Future<WriteFailure?> _changeTask(
    String id,
    Future<RoutineNews> Function(Task task, Day today) change,
  ) {
    return _saver.saveAndTell(() async {
      final task = await _ref.read(tasksRepositoryProvider).find(id);
      return task == null ? null : change(task, _ref.read(todayProvider));
    });
  }

  Future<RoutineNews> _saveDay(Task open, TaskDraft draft, Day today) async {
    final asked = await withNoteThatIsThere(_ref, draft);
    final edited = editTask(open, asked, today: today);
    if (edited == null) {
      // The form does not let it get here.
      throw ArgumentError('A routine needs a title.');
    }
    final tasks = _ref.read(tasksRepositoryProvider);
    await tasks.save(edited, note: asked.newNote);
    return (
      notice: savedOnlyThisDayText,
      barTime: _oneDayTime,
      created: null,
      sounds: _soundsOf(open, draft),
    );
  }

  List<AppSound> _soundsOf(Task before, TaskDraft draft) {
    return savedSounds(before: before.priority, after: draft.priority);
  }

  Future<List<RoutinePart>> _partsOf(Task open) {
    final routineId = open.routineId;
    if (routineId == null) {
      throw ArgumentError.value(open, 'open', 'has no routine');
    }
    return _ref.read(routinesRepositoryProvider).partsOf(routineId);
  }

  String _newId() => _ref.read(newIdProvider)();
}
