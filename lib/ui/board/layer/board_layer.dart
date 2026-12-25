/// What is open above the board, one at a time.
sealed class BoardLayer {
  /// Creates a layer.
  const BoardLayer();
}

/// The form of a task.
final class TaskFormLayer extends BoardLayer {
  /// Creates the form of the task [taskId], or of a new one without it.
  const TaskFormLayer({this.taskId});

  /// The task to edit, or null for a new one.
  final String? taskId;
}
