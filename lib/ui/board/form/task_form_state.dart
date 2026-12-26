import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/tasks/chosen_note.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_times.dart';
import 'package:terminasks/ui/board/form/task_form_opened.dart';
import 'package:terminasks/ui/board/form/task_form_values.dart';

/// What the form of a task shows.
final class TaskFormState with TaskFormValues {
  const TaskFormState._({
    required this._opened,
    required this.title,
    required this.description,
    required this.day,
    required this.start,
    required this.end,
    required this.priority,
    required this.category,
    required this.repetition,
    this.note,
    this._unreadCategoryId,
    this.isTitleMissing = false,
    this.failure,
  });

  /// The form of a new task, as it opens: for any time of [day]. Its
  /// [repetition] is null when it is not to repeat.
  factory TaskFormState.blank({
    required Day day,
    required Category? category,
    Repetition? repetition,
  }) {
    final opened = repetition ?? Repetition.none;
    return TaskFormState._(
      opened: (task: null, repetition: opened, isWholeRoutine: false),
      title: '',
      description: '',
      day: day,
      start: TaskTimes.anyTime.start,
      end: TaskTimes.anyTime.end,
      priority: TaskPriority.medium,
      category: category,
      repetition: opened,
    );
  }

  /// The form of [task], as it opens. [category], [note] and [repetition] are
  /// null when it has none, or no longer has it. With [isWholeRoutine], it is of
  /// every day of its routine. [unreadCategoryId] stands for an untold one.
  factory TaskFormState.of(
    Task task, {
    required Category? category,
    String? unreadCategoryId,
    ChosenNote? note,
    Repetition? repetition,
    bool isWholeRoutine = false,
  }) {
    final opened = repetition ?? Repetition.none;
    return TaskFormState._(
      opened: (task: task, repetition: opened, isWholeRoutine: isWholeRoutine),
      title: task.title,
      description: task.description,
      day: task.dueDay,
      start: task.hasNoTime ? TaskTimes.anyTime.start : task.startTime,
      end: task.hasNoTime ? TaskTimes.anyTime.end : task.endTime,
      priority: task.priority,
      category: category,
      repetition: opened,
      note: note,
      unreadCategoryId: unreadCategoryId,
    );
  }

  final TaskFormOpened _opened;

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

  // Of the task, until the field is changed.
  final String? _unreadCategoryId;

  /// The id of the category that is saved.
  String? get categoryId => category?.id ?? _unreadCategoryId;

  /// The note, or null.
  final ChosenNote? note;

  /// How it repeats.
  final Repetition repetition;

  /// Whether it was to be saved with no title, and still has the same one.
  final bool isTitleMissing;

  /// Why it was not saved or deleted, or null when nothing was refused since
  /// the last change.
  final String? failure;

  /// The task to edit, as it was when the form opened, or null for a new one.
  Task? get task => _opened.task;

  /// Whether the task to edit is of a routine.
  bool get isRoutine => task?.isRoutine ?? false;

  /// Whether it is of a whole routine, and not of a single day of it.
  bool get isWholeRoutine => _opened.isWholeRoutine;

  /// Whether it repeats in another way than when the form opened: such a change
  /// is never of a single day.
  bool get hasNewRepetition => repetition != _opened.repetition;

  /// The preset that the two hours make, or null when they make none.
  DayPreset? get preset => presetOf(start, end);

  /// What there is to save, with the hours corrected.
  TaskDraft get draft => TaskDraft(
    title: title,
    description: description,
    day: day,
    times: TaskTimes(start, end),
    priority: priority,
    categoryId: categoryId,
    note: note,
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
    ChosenNote? Function()? note,
    Repetition? repetition,
    bool? isTitleMissing,
    String? Function()? failure,
  }) {
    return TaskFormState._(
      opened: _opened,
      title: title ?? this.title,
      description: description ?? this.description,
      day: day ?? this.day,
      start: start == null ? this.start : start(),
      end: end ?? this.end,
      priority: priority ?? this.priority,
      category: category == null ? this.category : category(),
      unreadCategoryId: category == null ? _unreadCategoryId : null,
      note: note == null ? this.note : note(),
      repetition: repetition ?? this.repetition,
      isTitleMissing: isTitleMissing ?? this.isTitleMissing,
      failure: failure == null ? this.failure : failure(),
    );
  }

  @override
  Record get values => (
    opened: _opened,
    title: title,
    description: description,
    day: day,
    start: start,
    end: end,
    priority: priority,
    category: category,
    unreadCategoryId: _unreadCategoryId,
    note: note,
    repetition: repetition,
    isTitleMissing: isTitleMissing,
    failure: failure,
  );
}
