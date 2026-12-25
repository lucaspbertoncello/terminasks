import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/routines/routines_repository_provider.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/create_routine.dart';
import 'package:terminasks/domain/routines/change/cut_parts.dart';
import 'package:terminasks/domain/routines/change/edit_routine.dart';
import 'package:terminasks/domain/routines/change/end_repetition.dart';
import 'package:terminasks/domain/routines/change/repeat_task.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/change/stop_routine.dart';
import 'package:terminasks/domain/routines/notice/routine_notices.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/edit_task.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/ui/board/actions/task_landing.dart';
import 'package:terminasks/ui/board/actions/write_in_queue.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// What is told once a change is saved: on the status bar for [barTime], or in
/// a toast when there is none; and the ordinary task that was [created].
typedef _News = ({String notice, Duration? barTime, Task? created});

/// Does what the person asks of a routine, and tells what happened.
///
/// Each action runs whole inside the queue: the task, the parts and the day it
/// is are the ones that the writes before left. It gives null when it was saved
/// or when the task is gone, and otherwise why it was not saved, which is for
/// who asked to show.
class RoutineActions {
  /// Creates the actions over the providers of the app.
  const RoutineActions(this._ref);

  static const Duration _onAllTime = Duration(milliseconds: 1800);
  static const Duration _oneDayTime = Duration(milliseconds: 1600);

  final Ref _ref;

  /// Creates the routine that [draft] asks for on [weekdays].
  Future<WriteFailure?> create(TaskDraft draft, Weekdays weekdays) {
    return _saveAndTell(() {
      final created = createRoutine(
        draft,
        weekdays,
        routineId: _newId(),
        partId: _newId(),
        today: _ref.read(todayProvider),
      );
      return _apply(created);
    });
  }

  /// Makes a routine on [weekdays] from the ordinary task [taskId], with what
  /// [draft] says.
  Future<WriteFailure?> repeat(
    String taskId,
    TaskDraft draft,
    Weekdays weekdays,
  ) {
    return _changeTask(taskId, (task, today) {
      final repeated = repeatTask(
        task,
        draft,
        weekdays,
        routineId: _newId(),
        partId: _newId(),
        today: today,
      );
      return _apply(repeated);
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
      if (weekdays == null) {
        final ended = endRepetition(
          open,
          draft,
          parts: parts,
          dayTasks: await _ref.read(tasksRepositoryProvider).ofDay(open.day),
          newTaskId: _newId(),
          today: today,
        );
        return _apply(ended);
      }
      final edited = editRoutine(
        open,
        draft,
        weekdays,
        parts: parts,
        newPartId: _newId(),
        today: today,
      );
      return _apply(edited, barTime: _onAllTime);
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
      return _apply(stopRoutine(open, parts: parts, today: today));
    });
  }

  /// Saves by [change], given the task [id] as it is and the day it is. When
  /// the task is gone, nothing is saved and nothing is told.
  Future<WriteFailure?> _changeTask(
    String id,
    Future<_News> Function(Task task, Day today) change,
  ) {
    return _saveAndTell(() async {
      final task = await _ref.read(tasksRepositoryProvider).find(id);
      return task == null ? null : change(task, _ref.read(todayProvider));
    });
  }

  /// Runs [save] in the queue, and then tells what it gives.
  Future<WriteFailure?> _saveAndTell(Future<_News?> Function() save) async {
    _News? saved;
    final failure = await writeInQueue(_ref, () async => saved = await save());
    final news = saved;
    if (news != null && _ref.mounted) {
      _tell(news);
    }
    return failure;
  }

  void _tell(_News news) {
    final (:notice, :barTime, :created) = news;
    if (created != null) {
      // The day the person acted on is always its own.
      TaskLanding(_ref).ofCreation(created, created.day);
    }
    if (barTime == null) {
      _ref.read(toastProvider.notifier).show(notice);
      return;
    }
    _ref
        .read(statusMessageProvider.notifier)
        .show(notice, kind: StatusMessageKind.success, duration: barTime);
  }

  Future<_News> _apply(RoutineSave? save, {Duration? barTime}) async {
    if (save == null) {
      throw _untitled();
    }
    final (:change, :notice) = save;
    await _ref.read(routinesRepositoryProvider).apply(change);
    return (notice: notice, barTime: barTime, created: change.created);
  }

  Future<_News> _saveDay(Task open, TaskDraft draft, Day today) async {
    final edited = editTask(open, draft, today: today);
    if (edited == null) {
      throw _untitled();
    }
    await _ref.read(tasksRepositoryProvider).save(edited);
    return (notice: savedOnlyThisDayText, barTime: _oneDayTime, created: null);
  }

  Future<List<RoutinePart>> _partsOf(Task open) {
    final routineId = open.routineId;
    if (routineId == null) {
      throw ArgumentError.value(open, 'open', 'has no routine');
    }
    return _ref.read(routinesRepositoryProvider).partsOf(routineId);
  }

  String _newId() => _ref.read(newIdProvider)();

  // The form does not let it get here.
  ArgumentError _untitled() => ArgumentError('A routine needs a title.');
}
