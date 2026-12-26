import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// The most that the `length` of a title may be.
const int maxTaskTitleLength = 90;

/// The most that the `length` of a description may be.
const int maxTaskDescriptionLength = 280;

/// Something to be done on a day.
final class Task {
  /// Creates the task with the values as they are: the rules that give them are
  /// in `createTask` and in the functions that change a task.
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.day,
    required this.dueDay,
    required this.startTime,
    required this.endTime,
    required this.hasNoTime,
    required this.status,
    required this.priority,
    required this.position,
    required this.categoryId,
    required this.noteId,
    required this.lateFromDay,
    required this.doneOnDay,
    required this.routineId,
  });

  /// What tells this task from the others, and never changes.
  final String id;

  /// What is to be done.
  final String title;

  /// More about it, or empty.
  final String description;

  /// The day whose board the task is on.
  final Day day;

  /// The day of the deadline, which stays when the task is late.
  final Day dueDay;

  /// When it starts on [dueDay], or null when it has only a deadline.
  final ClockTime? startTime;

  /// The time of the deadline, on [dueDay].
  final ClockTime endTime;

  /// Whether it may be done at any time of the day.
  final bool hasNoTime;

  /// The column it is in.
  final TaskStatus status;

  /// How much it matters.
  final TaskPriority priority;

  /// The place in the column: the lowest one is on top.
  final double position;

  /// The category, or null.
  final String? categoryId;

  /// The note it points at, or null.
  final String? noteId;

  /// The day the delay started, or null when there is none.
  final Day? lateFromDay;

  /// The day it was done, or null when it is open.
  final Day? doneOnDay;

  /// The routine it came from, or null on an ordinary task.
  final String? routineId;

  /// Whether it came from a routine, and so never leaves its day.
  bool get isRoutine => routineId != null;

  /// This task with the given fields changed.
  ///
  /// A field that may be empty comes as a function, so that `() => null`
  /// empties it and nothing keeps it.
  Task copyWith({
    String? title,
    String? description,
    Day? day,
    Day? dueDay,
    ClockTime? Function()? startTime,
    ClockTime? endTime,
    bool? hasNoTime,
    TaskStatus? status,
    TaskPriority? priority,
    double? position,
    String? Function()? categoryId,
    String? Function()? noteId,
    Day? Function()? lateFromDay,
    Day? Function()? doneOnDay,
    String? Function()? routineId,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      day: day ?? this.day,
      dueDay: dueDay ?? this.dueDay,
      startTime: startTime == null ? this.startTime : startTime(),
      endTime: endTime ?? this.endTime,
      hasNoTime: hasNoTime ?? this.hasNoTime,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      position: position ?? this.position,
      categoryId: categoryId == null ? this.categoryId : categoryId(),
      noteId: noteId == null ? this.noteId : noteId(),
      lateFromDay: lateFromDay == null ? this.lateFromDay : lateFromDay(),
      doneOnDay: doneOnDay == null ? this.doneOnDay : doneOnDay(),
      routineId: routineId == null ? this.routineId : routineId(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Task &&
      other.id == id &&
      other.title == title &&
      other.description == description &&
      other.day == day &&
      other.dueDay == dueDay &&
      other.startTime == startTime &&
      other.endTime == endTime &&
      other.hasNoTime == hasNoTime &&
      other.status == status &&
      other.priority == priority &&
      other.position == position &&
      other.categoryId == categoryId &&
      other.noteId == noteId &&
      other.lateFromDay == lateFromDay &&
      other.doneOnDay == doneOnDay &&
      other.routineId == routineId;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    day,
    dueDay,
    startTime,
    endTime,
    hasNoTime,
    status,
    priority,
    position,
    categoryId,
    noteId,
    lateFromDay,
    doneOnDay,
    routineId,
  );

  @override
  String toString() =>
      'Task(id: $id, title: $title, description: $description, day: $day, '
      'dueDay: $dueDay, startTime: $startTime, endTime: $endTime, '
      'hasNoTime: $hasNoTime, status: ${status.code}, '
      'priority: ${priority.name}, position: $position, '
      'categoryId: $categoryId, noteId: $noteId, '
      'lateFromDay: $lateFromDay, doneOnDay: $doneOnDay, '
      'routineId: $routineId)';
}
