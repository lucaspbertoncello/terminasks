import 'dart:math';

import 'package:drift/drift.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/guard_write.dart';
import 'package:terminasks/data/notes/note_rows.dart';
import 'package:terminasks/data/tasks/read_tasks.dart';
import 'package:terminasks/data/tasks/task_rows.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/new_note.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/tasks/rollover.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_position.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// Reads and saves the tasks, the ordinary ones and the days of the routines.
///
/// A day of a routine is a task like the others, even when nobody touched it:
/// it gets its row the first time it is saved or deleted. What was removed from
/// its day counts as gone: no read brings it and no write changes it. Each
/// write throws a `WriteFailure` when the database refuses it.
class TasksRepository {
  /// Creates the repository over a database, with `now` as its clock.
  const TasksRepository(this._database, {required this._now});

  final AppDatabase _database;
  final DateTime Function() _now;

  /// The tasks on the boards from [first] to [last], both included, now and
  /// after each change. They come in no order.
  Stream<List<Task>> watchBetween(Day first, Day last) {
    // It only tells that something changed: the tasks come from two queries.
    // Drift gives the same stream to equal texts, whatever they read, and the
    // comment keeps this one apart.
    return _database
        .customSelect(
          'SELECT 1 /* tasks of the days */',
          readsFrom: {
            _database.tasksTable,
            _database.routineVersionsTable,
            _database.routineVersionWeekdaysTable,
          },
        )
        .watch()
        .asyncMap((_) => readTasksBetween(_database, first, last));
  }

  /// The tasks on the board of [day], in no order.
  Future<List<Task>> ofDay(Day day) => readTasksBetween(_database, day, day);

  /// The task with this [id], or null when there is none.
  Future<Task?> find(String id) async {
    final saved = await _select((row) => row.id.equals(id)).getSingleOrNull();
    final routineDay = routineDayOf(id);
    if (saved != null || routineDay == null) {
      return saved;
    }
    final tasks = await ofDay(routineDay.day);
    return tasks.where((task) => task.id == id).firstOrNull;
  }

  /// Saves the new [task] and, before it, the new [note] that it points at.
  ///
  /// Both are saved, or none.
  Future<void> add(Task task, {NewNote? note}) {
    return guardWrite(
      () => _database.transaction(() async {
        final at = _now();
        await _addNote(note, at);
        final row = newTaskRow(task, createdAt: at);
        await _database.into(_database.tasksTable).insert(row);
      }),
    );
  }

  /// Saves what changed in [task] and, before it, the new [note] that it points
  /// at. When the task is gone, nothing is written.
  Future<void> save(Task task, {NewNote? note}) {
    return _changeWhenThere(task.id, (_) async {
      final at = _now();
      await _addNote(note, at);
      await _put(task, at: at);
    });
  }

  /// Deletes the task with this [id], when there is one. The one of a routine
  /// is only marked as removed, so that the routine does not bring it back.
  Future<void> delete(String id) {
    return _changeWhenThere(
      id,
      (task) => task.isRoutine
          ? _put(task, at: _now(), isRemoved: true)
          : _deleteRow(id),
    );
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
          await _put(task, at: updatedAt);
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
    final late = await _select(
      (row) =>
          row.day.equalsValue(today) & row.status.equals(TaskStatus.late.code),
    ).get();
    final positions = [for (final task in late) task.position];
    final lowest = positions.isEmpty ? null : positions.reduce(max);
    return positionBetween(lowest, null);
  }

  /// Runs [change] over the task with this [id] as it is now, or nothing when
  /// it is gone.
  Future<void> _changeWhenThere(
    String id,
    Future<void> Function(Task task) change,
  ) {
    return guardWrite(
      () => _database.transaction(() async {
        final task = await find(id);
        if (task != null) {
          await change(task);
        }
      }),
    );
  }

  /// Gives [note], when there is one, its row at the root of the book.
  Future<void> _addNote(NewNote? note, DateTime at) async {
    if (note != null) {
      final row = newNoteRow(note, folderId: null, at: at);
      await _database.into(_database.notesTable).insert(row);
    }
  }

  /// Writes [task] over its row, or gives it one.
  Future<void> _put(
    Task task, {
    required DateTime at,
    bool isRemoved = false,
  }) async {
    final removed = Value(isRemoved);
    await _database
        .into(_database.tasksTable)
        .insert(
          newTaskRow(task, createdAt: at).copyWith(removed: removed),
          onConflict: DoUpdate(
            (_) =>
                changedTaskRow(task, updatedAt: at).copyWith(removed: removed),
          ),
        );
  }

  Future<void> _deleteRow(String id) async {
    final query = _database.delete(_database.tasksTable)
      ..where((row) => row.id.equals(id));
    await query.go();
  }

  /// The saved tasks of [condition], without the removed.
  Selectable<Task> _select(
    Expression<bool> Function($TasksTableTable row) condition,
  ) {
    final query = _database.select(_database.tasksTable)
      ..where((row) => row.removed.not() & condition(row));
    return query.map(taskFromRow);
  }
}
