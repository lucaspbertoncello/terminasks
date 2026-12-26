import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/agenda/place_in_agenda.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/move_task.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/tasks/task_times.dart';
import 'package:terminasks/ui/board/actions/change_on_trip.dart';
import 'package:terminasks/ui/board/actions/deselect_deleted.dart';
import 'package:terminasks/ui/board/actions/roll_over.dart';
import 'package:terminasks/ui/board/actions/save_draft.dart';
import 'package:terminasks/ui/board/actions/task_landing.dart';
import 'package:terminasks/ui/board/actions/write_in_queue.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// Does what the person asks of a task, and tells how it went.
///
/// The screen follows the database: an action only saves, one after the other
/// in the queue of writes. On the board, a task that changes its column or its
/// day begins its trip before that, and the board ends it.
class TaskActions {
  /// Creates the actions over the providers of the app.
  const TaskActions(this._ref);

  final Ref _ref;

  TaskLanding get _landing => TaskLanding(_ref);

  /// Completes the task with this [id], or reopens it when it is done.
  ///
  /// Gives null when it is gone or could not be saved.
  Future<TaskChange?> toggle(String id) {
    return _change(id, (task, today) => toggleTask(task, today: today));
  }

  /// Takes the task with this [id] to the top of the column [to].
  ///
  /// Gives null when it is gone, is already there, is refused by the column or
  /// could not be saved.
  Future<TaskChange?> move(String id, TaskStatus to) {
    return _change(id, (task, today) => moveTask(task, to, today: today));
  }

  /// Takes the task with this [id] to the column [to], at [position] when it
  /// stays in the open day, or else on top of where it falls.
  ///
  /// Gives null when [move] would, but not for the column where it already is.
  Future<TaskChange?> drop(
    String id, {
    required TaskStatus to,
    required double position,
  }) {
    final openDay = _ref.read(openDayProvider);
    return _change(
      id,
      (task, today) => moveTask(task, to, today: today),
      place: (task) =>
          task.day == openDay ? task.copyWith(position: position) : null,
    );
  }

  /// Takes the task with this [id] to [day], at [times], as the agenda does. It
  /// keeps its place in the column, and one of a routine keeps its day.
  ///
  /// Gives null when it is gone, is done, would stay the same or could not be
  /// saved.
  Future<TaskChange?> reschedule(
    String id, {
    required Day day,
    required TaskTimes times,
  }) {
    return _change(
      id,
      (task, today) => task.status == TaskStatus.done
          ? null
          : placeInAgenda(task, day: day, times: times, today: today),
      place: (task) => task,
      land: (change, _) => _landing.ofReschedule(change.after, times: times),
    );
  }

  /// Creates the task that [draft] asks for, on top of its column.
  ///
  /// Gives null when it was saved, and otherwise why not, which is for who
  /// asked to show.
  Future<WriteFailure?> create(TaskDraft draft) {
    return _saveAndLand(() => saveNewTask(_ref, draft), _landing.ofCreation);
  }

  /// Changes the task with this [id] to what [draft] says. It keeps its place
  /// in the column.
  ///
  /// Gives null when it was saved or is gone, and otherwise why it was not
  /// saved, which is for who asked to show.
  Future<WriteFailure?> edit(String id, TaskDraft draft) {
    return _saveAndLand(() => saveEditedTask(_ref, id, draft), _landing.ofEdit);
  }

  /// Deletes the task with this [id], and says nothing: that is for who asked.
  ///
  /// Gives null when it is gone, and otherwise why it is not.
  Future<WriteFailure?> remove(String id) async {
    final failure = await _write(
      () => _ref.read(tasksRepositoryProvider).delete(id),
    );
    if (failure == null && _ref.mounted) {
      deselectDeleted(_ref, id);
    }
    return failure;
  }

  /// Turns the day to [today], which gets what was left open in the days before
  /// it, and says nothing: that is for who asked.
  Future<RollOver> rollOver(Day today) => rollOverTo(_ref, today);

  /// Changes the task by [rule] in the queue, and has [land] tell what happened:
  /// without it, the column where the task went.
  Future<TaskChange?> _change(
    String id,
    TaskRule rule, {
    TaskPlace? place,
    void Function(TaskChange change, Day openDay)? land,
  }) async {
    // The day the person acted on: another one may open before the write ends.
    final openDay = _ref.read(openDayProvider);
    TaskChange? change;
    String? failure;
    try {
      change = await _ref
          .read(writeQueueProvider)
          .run(() => changeOnTrip(_ref, id, rule, place: place));
    } on WriteFailure catch (refusal) {
      failure = writeFailureText(refusal);
    } on Exception {
      failure = readFailureText;
    }
    if (!_ref.mounted) {
      return change;
    }
    if (failure != null) {
      _ref.read(statusMessageProvider.notifier).showFailure(failure);
    }
    if (change != null) {
      (land ?? _landMove)(change, openDay);
    }
    return change;
  }

  void _landMove(TaskChange change, Day openDay) {
    final (:before, :after) = change;
    if (after.status != before.status) {
      _landing.ofMove(before, after, openDay: openDay);
    }
  }

  /// Saves a task by [save], and has [land] tell where it went.
  Future<WriteFailure?> _saveAndLand(
    Future<Task?> Function() save,
    void Function(Task task, Day openDay) land,
  ) async {
    // The day the person acted on: another one may open before the write ends.
    final openDay = _ref.read(openDayProvider);
    Task? saved;
    final failure = await _write(() async => saved = await save());
    final task = saved;
    if (task != null && _ref.mounted) {
      land(task, openDay);
    }
    return failure;
  }

  /// Runs [write] in the queue, and gives why nothing was saved.
  Future<WriteFailure?> _write(Future<void> Function() write) {
    return writeInQueue(_ref, write);
  }
}
