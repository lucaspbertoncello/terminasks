import 'package:drift/drift.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/guard_write.dart';
import 'package:terminasks/data/notes/note_rows.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/data/tasks/task_rows.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/new_note.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// Reads the parts of the routines, and saves what changes in a routine.
class RoutinesRepository {
  /// Creates the repository over a database, with `now` as its clock.
  const RoutinesRepository(this._database, {required this._now});

  final AppDatabase _database;
  final DateTime Function() _now;

  /// The parts of every routine, now and after each change: in the order the
  /// routines were born, then by the day each part starts.
  Stream<List<RoutinePart>> watchParts() => watchEveryPart(_database);

  /// The parts of the routine [routineId], by the day each one starts.
  Future<List<RoutinePart>> partsOf(String routineId) {
    return readParts(_database, routineId: routineId);
  }

  /// Saves all of [change], or nothing. The new [note] enters with it, at the
  /// root of the book, only when something in it points at that note.
  ///
  /// Throws a `WriteFailure` when the database refuses it.
  Future<void> apply(RoutineChange change, {NewNote? note}) {
    return guardWrite(
      () => _database.transaction(() async {
        final at = _now();
        if (note != null && change.pointsAt(note.id)) {
          final row = newNoteRow(note, folderId: null, at: at);
          await _database.into(_database.notesTable).insert(row);
        }
        await _saveRoutine(change.routineId, at);
        await _saveParts(change, at);
        await _saveTasks(change, at);
      }),
    );
  }

  Future<void> _saveRoutine(String id, DateTime at) async {
    await _database
        .into(_database.routinesTable)
        .insert(
          RoutineRow(id: id, createdAt: at, updatedAt: at),
          onConflict: DoUpdate(
            (_) => RoutinesTableCompanion(updatedAt: Value(at)),
          ),
        );
  }

  Future<void> _saveParts(RoutineChange change, DateTime at) async {
    final saved = {
      for (final part in await readParts(
        _database,
        routineId: change.routineId,
      ))
        part.id: part,
    };
    final gone = saved.keys.toSet().difference({
      for (final part in change.parts) part.id,
    });
    await _deleteParts(gone);
    for (final part in change.parts) {
      final before = saved[part.id];
      if (before == null) {
        final row = newPartRow(part, createdAt: at);
        await _database.into(_database.routineVersionsTable).insert(row);
        await _saveWeekdays(part);
      } else if (before != part) {
        await _updatePart(part, at);
        await _saveWeekdays(part);
      }
    }
  }

  // The weekdays go away with their part.
  Future<void> _deleteParts(Set<String> ids) async {
    final query = _database.delete(_database.routineVersionsTable)
      ..where((row) => row.id.isIn(ids));
    await query.go();
  }

  Future<void> _updatePart(RoutinePart part, DateTime at) async {
    final query = _database.update(_database.routineVersionsTable)
      ..where((row) => row.id.equals(part.id));
    await query.write(changedPartRow(part, updatedAt: at));
  }

  Future<void> _saveWeekdays(RoutinePart part) async {
    final table = _database.routineVersionWeekdaysTable;
    final before = _database.delete(table)
      ..where((row) => row.routineVersionId.equals(part.id));
    await before.go();
    for (final row in weekdayRows(part)) {
      await _database.into(table).insert(row);
    }
  }

  Future<void> _saveTasks(RoutineChange change, DateTime at) async {
    if (change.dropsOpenSince case final day?) {
      await _dropOpenSince(day, routineId: change.routineId);
    }
    for (final task in change.updated) {
      await _updateTask(task, at);
    }
    if (change.created case final task?) {
      final row = newTaskRow(task, createdAt: at);
      await _database.into(_database.tasksTable).insert(row);
    }
  }

  Future<void> _dropOpenSince(Day day, {required String routineId}) async {
    final query = _database.delete(_database.tasksTable)
      ..where(
        (row) =>
            row.routineId.equals(routineId) &
            row.day.isBiggerOrEqualValue(day.code) &
            row.status.isNotValue(TaskStatus.done.code),
      );
    await query.go();
  }

  Future<void> _updateTask(Task task, DateTime at) async {
    final query = _database.update(_database.tasksTable)
      ..where((row) => row.id.equals(task.id));
    await query.write(changedTaskRow(task, updatedAt: at));
  }
}
