import 'package:terminasks/domain/tasks/task.dart';

/// What is open above the board, one at a time.
sealed class BoardLayer {
  /// Creates a layer.
  const BoardLayer();

  /// Whether it darkens the whole window, and nothing behind it answers.
  bool get coversWindow => true;
}

/// The form of a task.
final class TaskFormLayer extends BoardLayer {
  /// Creates the form of the task [taskId], or of a new one without it.
  const TaskFormLayer({this.taskId});

  /// The task to edit, or null for a new one.
  final String? taskId;
}

/// The help with the keys of the app.
final class HelpLayer extends BoardLayer {
  /// Creates the help.
  const HelpLayer();
}

/// The calendar of the month, under the date. The board stays alive under it.
final class MonthCalendarLayer extends BoardLayer {
  /// Creates the calendar.
  const MonthCalendarLayer();

  @override
  bool get coversWindow => false;
}

/// The question of whether to delete a task, at the foot of the window. The
/// board stays alive over it.
final class DeleteQuestionLayer extends BoardLayer {
  /// Creates the question about [task].
  const DeleteQuestionLayer(this.task);

  /// The task to delete.
  final Task task;

  @override
  bool get coversWindow => false;
}
