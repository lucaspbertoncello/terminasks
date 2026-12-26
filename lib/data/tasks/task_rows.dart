import 'package:drift/drift.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// The task saved in [row].
Task taskFromRow(TaskRow row) {
  return Task(
    id: row.id,
    title: row.title,
    description: row.description,
    day: row.day,
    dueDay: row.dueDay,
    startTime: row.startTime,
    endTime: row.endTime,
    hasNoTime: row.noTime,
    status: TaskStatus.values.singleWhere(
      (status) => status.code == row.status,
    ),
    priority: TaskPriority.ofLevel(row.priority),
    position: row.position,
    categoryId: row.categoryId,
    noteId: row.noteId,
    lateFromDay: row.lateFromDay,
    doneOnDay: row.doneOnDay,
    routineId: row.routineId,
  );
}

/// The columns that [task] knows, and when it changed.
///
/// The others, as when it was created, are left out: an update does not touch
/// them.
TasksTableCompanion changedTaskRow(Task task, {required DateTime updatedAt}) {
  return TasksTableCompanion(
    id: Value(task.id),
    title: Value(task.title),
    description: Value(task.description),
    day: Value(task.day),
    dueDay: Value(task.dueDay),
    noTime: Value(task.hasNoTime),
    startTime: Value(task.startTime),
    endTime: Value(task.endTime),
    status: Value(task.status.code),
    priority: Value(task.priority.level),
    position: Value(task.position),
    categoryId: Value(task.categoryId),
    noteId: Value(task.noteId),
    lateFromDay: Value(task.lateFromDay),
    doneOnDay: Value(task.doneOnDay),
    routineId: Value(task.routineId),
    updatedAt: Value(updatedAt),
  );
}

/// The whole row of a new [task].
TasksTableCompanion newTaskRow(Task task, {required DateTime createdAt}) {
  return changedTaskRow(
    task,
    updatedAt: createdAt,
  ).copyWith(removed: const Value(false), createdAt: Value(createdAt));
}
