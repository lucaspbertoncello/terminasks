import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/create_task.dart';
import 'package:terminasks/domain/tasks/edit_task.dart';
import 'package:terminasks/domain/tasks/move_task.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_position.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/actions/deselect_deleted.dart';
import 'package:terminasks/ui/board/actions/task_landing.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// A task as it was and as it was saved.
typedef TaskChange = ({Task before, Task after});

/// How a rule leaves [task] on [today], or null when it refuses the change.
typedef _TaskRule = Task? Function(Task task, Day today);

/// Does what the person asks of a task, and tells how it went.
///
/// The screen follows the database: an action only saves, one after the other
/// in the queue of writes. A task that changes its column or its day begins its
/// trip before that, and the board ends it.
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

  /// Creates the task that [draft] asks for, on top of its column.
  ///
  /// Gives null when it was saved, and otherwise why not, which is for who asked
  /// to show.
  Future<WriteFailure?> create(TaskDraft draft) {
    return _saveAndLand(() => _createAndSave(draft), _landing.ofCreation);
  }

  /// Changes the task with this [id] to what [draft] says. It keeps its place
  /// in the column.
  ///
  /// Gives null when it was saved or is gone, and otherwise why it was not
  /// saved, which is for who asked to show.
  Future<WriteFailure?> edit(String id, TaskDraft draft) {
    return _saveAndLand(() => _editAndSave(id, draft), _landing.ofEdit);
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

  Future<TaskChange?> _change(String id, _TaskRule rule) async {
    // The day the person acted on: another one may open before the write ends.
    final openDay = _ref.read(openDayProvider);
    TaskChange? change;
    String? failure;
    try {
      change = await _ref
          .read(writeQueueProvider)
          .run(() => _applyAndSave(id, rule));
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
      _landing.ofMove(change.before, change.after, openDay: openDay);
    }
    return change;
  }

  /// Runs whole inside the queue: the task and the day are the ones that the
  /// writes before left.
  Future<TaskChange?> _applyAndSave(String id, _TaskRule rule) async {
    final tasks = _ref.read(tasksRepositoryProvider);
    final today = _ref.read(todayProvider);
    final before = await tasks.find(id);
    final changed = before == null ? null : rule(before, today);
    if (before == null || changed == null || changed == before) {
      return null;
    }
    final after = placeOnTop(changed, await tasks.ofDay(changed.day));
    await _saveOnTrip(after);
    return (before: before, after: after);
  }

  /// Saves [after], which begins its trip. A write that is refused ends it.
  Future<void> _saveOnTrip(Task after) async {
    final trips = _ref.read(taskTripsProvider.notifier);
    final tasks = _ref.read(tasksRepositoryProvider);
    final number = trips.start(after);
    try {
      await tasks.save(after);
    } on Object {
      trips.end(after.id, number);
      rethrow;
    }
  }

  Future<Task?> _createAndSave(TaskDraft draft) async {
    final tasks = _ref.read(tasksRepositoryProvider);
    final created = createTask(
      draft,
      id: _ref.read(newIdProvider)(),
      today: _ref.read(todayProvider),
    );
    if (created == null) {
      throw _untitled();
    }
    final task = placeOnTop(created, await tasks.ofDay(created.day));
    await tasks.add(task);
    return task;
  }

  Future<Task?> _editAndSave(String id, TaskDraft draft) async {
    final tasks = _ref.read(tasksRepositoryProvider);
    final today = _ref.read(todayProvider);
    final before = await tasks.find(id);
    if (before == null) {
      return null;
    }
    final after = editTask(before, draft, today: today);
    if (after == null) {
      throw _untitled();
    }
    await tasks.save(after);
    return after;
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
  Future<WriteFailure?> _write(Future<void> Function() write) async {
    try {
      await _ref.read(writeQueueProvider).run(write);
      return null;
    } on WriteFailure catch (failure) {
      return failure;
    } on Exception catch (error) {
      // A reading that failed before the write.
      return WriteFailure(isDiskFull: false, cause: error);
    }
  }

  // The form does not let it get here.
  ArgumentError _untitled() => ArgumentError('A task needs a title.');
}
