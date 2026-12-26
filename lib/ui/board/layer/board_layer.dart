import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

/// What is open above the board, one at a time.
sealed class BoardLayer {
  /// Creates a layer.
  const BoardLayer();

  /// Whether it darkens the whole window, and nothing behind it answers.
  bool get coversWindow => true;

  /// Whether it takes the place of the messages on the status bar.
  bool get coversMessages => false;
}

/// The form of a task.
final class TaskFormLayer extends BoardLayer {
  /// Creates the form of [target].
  const TaskFormLayer(this.target);

  /// What the form opens on.
  final TaskFormTarget target;
}

/// The help with the keys of the app.
final class HelpLayer extends BoardLayer {
  /// Creates the help.
  const HelpLayer();
}

/// The panel where the categories are renamed, recolored, deleted and created.
final class CategoriesLayer extends BoardLayer {
  /// Creates the panel.
  const CategoriesLayer();
}

/// The list of the routines, each to edit or to stop, and a new one to create.
final class RoutineListLayer extends BoardLayer {
  /// Creates the list.
  const RoutineListLayer();
}

/// The panel of the copies of the data, each to restore from, and the key of
/// the bucket where they go.
final class BackupsLayer extends BoardLayer {
  /// Creates the panel.
  const BackupsLayer();
}

/// The line at the foot of the window where a command is written, with what it
/// suggests above it. The board stays alive behind them.
final class CommandLineLayer extends BoardLayer {
  /// Creates the command line.
  const CommandLineLayer();

  @override
  bool get coversWindow => false;

  @override
  bool get coversMessages => true;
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

  @override
  bool get coversMessages => true;
}
