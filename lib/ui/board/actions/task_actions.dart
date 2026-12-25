import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category_ids.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/move_task.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_position.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// A task as it was and as it was saved.
typedef TaskChange = ({Task before, Task after});

/// How a rule leaves [task] on [today], or null when it refuses the change.
typedef _TaskRule = Task? Function(Task task, Day today);

/// Does what the person asks of a task, and tells how it went.
///
/// The screen follows the database: an action only saves, one after the other
/// in the queue of writes.
class TaskActions {
  /// Creates the actions over the providers of the app.
  const TaskActions(this._ref);

  static const Duration _failureDuration = Duration(seconds: 7);

  final Ref _ref;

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
      _tellFailure(failure);
    }
    if (change != null) {
      _land(change, openDay);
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
    await tasks.save(after);
    return (before: before, after: after);
  }

  void _tellFailure(String text) {
    _ref
        .read(statusMessageProvider.notifier)
        .show(
          text,
          kind: StatusMessageKind.failure,
          duration: _failureDuration,
        );
  }

  /// Tells where the task went, and selects it when it is still in sight.
  void _land(TaskChange change, Day openDay) {
    final (:before, :after) = change;
    _ref.read(announceProvider)(movedAnnouncement(after));
    final notice = landingNotice(
      before,
      after,
      openDay: openDay,
      today: _ref.read(todayProvider),
    );
    if (notice != null) {
      _ref.read(toastProvider.notifier).show(notice);
      return;
    }
    if (_ref.read(openDayProvider) != after.day) {
      return; // Another day was opened before the write ended.
    }
    final selection = _ref.read(selectedTaskProvider.notifier);
    if (_isShown(after)) {
      selection.select(after.id);
      return;
    }
    if (_ref.read(selectedTaskProvider) == after.id) {
      selection.clear();
    }
    _ref.read(statusMessageProvider.notifier).show(leftFilterText);
  }

  bool _isShown(Task task) {
    final categories = _ref.read(categoriesProvider).value ?? const [];
    return _ref
        .read(boardFilterProvider)
        .matches(task, categoryIds: categoryIds(categories));
  }
}
