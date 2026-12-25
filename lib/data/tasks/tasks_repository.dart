import 'dart:math';

import 'package:drift/drift.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/guard_write.dart';
import 'package:terminasks/data/tasks/task_rows.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/rollover.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_position.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// Reads and saves the tasks.
///
/// What was removed from its day counts as gone: no read brings it and no
/// write changes it. Each write throws a `WriteFailure` when the database
/// refuses it.
class TasksRepository {
  /// Creates the repository over a database, with `now` as its clock.
  const TasksRepository(this._database, {required this._now});

  final AppDatabase _database;
  final DateTime Function() _now;

  /// The tasks on the boards from [first] to [last], both included, now and
  /// after each change. They come in no order.
  Stream<List<Task>> watchBetween(Day first, Day last) {
    return _select((row) => row.day.isBetweenValues(first.code, last.code))
        .watch();
  }

  /// The tasks on the board of [day], in no order.
  Future<List<Task>> ofDay(Day day) {
    return _select((row) => row.day.equalsValue(day)).get();
  }

  /// The task with this [id], or null when there is none.
  Future<Task?> find(String id) {
    return _select((row) => row.id.equals(id)).getSingleOrNull();
  }

  /// Saves the new [task].
  Future<void> add(Task task) {
    final row = newTaskRow(task, createdAt: _now());
    return guardWrite(() => _database.into(_database.tasksTable).insert(row));
  }

  /// Saves what changed in [task]. When it is gone, nothing is written.
  Future<void> save(Task task) {
    return guardWrite(() => _update(task, updatedAt: _now()));
  }

  /// Deletes the task with this [id], when there is one.
  Future<void> delete(String id) {
    final query = _database.delete(_database.tasksTable)
      ..where((row) => _isSaved(row, id));
    return guardWrite(query.go);
  }

  /// Takes what was left open before [today] to its late ones, below the ones
  /// already there, and gives the tasks that moved.
  ///
  /// All of them move, or none.
  Future<List<Task>> rollOverTo(Day today) async {
    // A transaction asks to write as soon as it opens. With nothing to move, it
    // would wait in vain for a file that another program holds.
    if ((await _leftBefore(today)).isEmpty) {
      return const [];
    }
    return guardWrite(
      () => _database.transaction(() async {
        final moved = rollOver(
          await _leftBefore(today),
          today: today,
          startPosition: await _positionBelowLate(today),
        );
        final updatedAt = _now();
        for (final task in moved) {
          await _update(task, updatedAt: updatedAt);
        }
        return moved;
      }),
    );
  }

  Future<List<Task>> _leftBefore(Day today) {
    return _select(
      (row) =>
          row.status.isNotValue(TaskStatus.done.code) &
          row.day.isSmallerThanValue(today.code) &
          row.routineId.isNull(),
    ).get();
  }

  Future<double> _positionBelowLate(Day today) async {
    final positions = [
      for (final task in await ofDay(today))
        if (task.status == TaskStatus.late) task.position,
    ];
    final lowest = positions.isEmpty ? null : positions.reduce(max);
    return positionBetween(lowest, null);
  }

  Future<void> _update(Task task, {required DateTime updatedAt}) async {
    final query = _database.update(_database.tasksTable)
      ..where((row) => _isSaved(row, task.id));
    await query.write(changedTaskRow(task, updatedAt: updatedAt));
  }

  Selectable<Task> _select(
    Expression<bool> Function($TasksTableTable row) condition,
  ) {
    final query = _database.select(_database.tasksTable)
      ..where((row) => row.removed.not() & condition(row));
    return query.map(taskFromRow);
  }

  Expression<bool> _isSaved($TasksTableTable row, String id) {
    return row.id.equals(id) & row.removed.not();
  }
}
