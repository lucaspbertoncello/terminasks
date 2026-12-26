import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/new_note.dart';
import 'package:terminasks/domain/tasks/chosen_note.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

/// What the form gives when a task is created or edited.
final class TaskDraft {
  /// Creates the draft, with no space at the ends of [title] and [description].
  TaskDraft({
    required String title,
    required String description,
    required this.day,
    required this.times,
    required this.priority,
    required this.categoryId,
    required this.note,
  }) : title = title.trim(),
       description = description.trim();

  /// What is to be done. A draft with an empty one becomes no task.
  final String title;

  /// More about it, or empty.
  final String description;

  /// The day of the deadline.
  final Day day;

  /// The hours on [day].
  final TaskTimes times;

  /// How much it matters.
  final TaskPriority priority;

  /// The category, or null.
  final String? categoryId;

  /// The note, or null.
  final ChosenNote? note;

  /// The note to create along with the task, named after it, or null when there
  /// is none to create.
  NewNote? get newNote {
    final note = this.note;
    if (note == null || !note.isNew) {
      return null;
    }
    return NewNote.ofTask(id: note.id, title: title, description: description);
  }

  /// This draft with [note] in the place of its note.
  TaskDraft withNote(ChosenNote? note) {
    return TaskDraft(
      title: title,
      description: description,
      day: day,
      times: times,
      priority: priority,
      categoryId: categoryId,
      note: note,
    );
  }

  /// This draft with no category.
  TaskDraft withoutCategory() {
    return TaskDraft(
      title: title,
      description: description,
      day: day,
      times: times,
      priority: priority,
      categoryId: null,
      note: note,
    );
  }

  /// This draft with its deadline on [day].
  TaskDraft onDay(Day day) {
    return TaskDraft(
      title: title,
      description: description,
      day: day,
      times: times,
      priority: priority,
      categoryId: categoryId,
      note: note,
    );
  }
}
