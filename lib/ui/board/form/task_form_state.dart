import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

/// What the form of a task shows.
final class TaskFormState {
  const TaskFormState._({
    required this.task,
    required this.title,
    required this.description,
    required this.day,
    required this.start,
    required this.end,
    required this.priority,
    required this.category,
    this.isTitleMissing = false,
    this.failure,
  });

  /// The form of a new task, as it opens: for any time of [day].
  factory TaskFormState.blank({required Day day, required Category? category}) {
    return TaskFormState._(
      task: null,
      title: '',
      description: '',
      day: day,
      start: TaskTimes.anyTime.start,
      end: TaskTimes.anyTime.end,
      priority: TaskPriority.medium,
      category: category,
    );
  }

  /// The form of [task], as it opens. Its [category] is null when it has none
  /// or when the one it had is gone.
  factory TaskFormState.of(Task task, {required Category? category}) {
    final hasNoTime = task.hasNoTime;
    return TaskFormState._(
      task: task,
      title: task.title,
      description: task.description,
      day: task.dueDay,
      start: hasNoTime ? TaskTimes.anyTime.start : task.startTime,
      end: hasNoTime ? TaskTimes.anyTime.end : task.endTime,
      priority: task.priority,
      category: category,
    );
  }

  /// The task to edit, as it was when the form opened, or null for a new one.
  final Task? task;

  /// The title, as it was written.
  final String title;

  /// The description, as it was written.
  final String description;

  /// The day of the deadline.
  final Day day;

  /// When it starts, or null when it has only a deadline.
  final ClockTime? start;

  /// The time of the deadline, which may still come before the [start].
  final ClockTime end;

  /// How much it matters.
  final TaskPriority priority;

  /// The category, or null.
  final Category? category;

  /// Whether it was to be saved with no title, and still has the same one.
  final bool isTitleMissing;

  /// Why it was not saved or deleted, or null when nothing was refused since
  /// the last change.
  final String? failure;

  /// The preset that the two hours make, or null when they make none.
  DayPreset? get preset => presetOf(start, end);

  /// What there is to save, with the hours corrected.
  TaskDraft get draft => TaskDraft(
    title: title,
    description: description,
    day: day,
    times: TaskTimes(start, end),
    priority: priority,
    categoryId: category?.id,
  );

  /// This state with the given fields changed.
  ///
  /// A field that may be empty comes as a function, so that `() => null`
  /// empties it and nothing keeps it.
  TaskFormState copyWith({
    String? title,
    String? description,
    Day? day,
    ClockTime? Function()? start,
    ClockTime? end,
    TaskPriority? priority,
    Category? Function()? category,
    bool? isTitleMissing,
    String? Function()? failure,
  }) {
    return TaskFormState._(
      task: task,
      title: title ?? this.title,
      description: description ?? this.description,
      day: day ?? this.day,
      start: start == null ? this.start : start(),
      end: end ?? this.end,
      priority: priority ?? this.priority,
      category: category == null ? this.category : category(),
      isTitleMissing: isTitleMissing ?? this.isTitleMissing,
      failure: failure == null ? this.failure : failure(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TaskFormState &&
      other.task == task &&
      other.title == title &&
      other.description == description &&
      other.day == day &&
      other.start == start &&
      other.end == end &&
      other.priority == priority &&
      other.category == category &&
      other.isTitleMissing == isTitleMissing &&
      other.failure == failure;

  @override
  int get hashCode => Object.hash(
    task,
    title,
    description,
    day,
    start,
    end,
    priority,
    category,
    isTitleMissing,
    failure,
  );

  @override
  String toString() =>
      'TaskFormState(task: $task, title: $title, description: $description, '
      'day: $day, start: $start, end: $end, priority: ${priority.name}, '
      'category: $category, isTitleMissing: $isTitleMissing, '
      'failure: $failure)';
}
