/// What the form of a task opens on.
///
/// Two of them are equal when they open the same form.
sealed class TaskFormTarget {
  /// Creates a target.
  const TaskFormTarget();
}

/// A task that does not exist yet.
final class NewTaskTarget extends TaskFormTarget {
  /// Creates the target. With [isRepeated], the form opens with `todo dia`
  /// chosen.
  const NewTaskTarget({this.isRepeated = false});

  /// Whether what is asked for is a new fixed task.
  final bool isRepeated;

  @override
  bool operator ==(Object other) =>
      other is NewTaskTarget && other.isRepeated == isRepeated;

  @override
  int get hashCode => Object.hash(NewTaskTarget, isRepeated);

  @override
  String toString() => 'NewTaskTarget(isRepeated: $isRepeated)';
}

/// A task of the board, the one of a routine on its day too.
final class TaskTarget extends TaskFormTarget {
  /// Creates the target of the task [id].
  const TaskTarget(this.id);

  /// The task to edit.
  final String id;

  @override
  bool operator ==(Object other) => other is TaskTarget && other.id == id;

  @override
  int get hashCode => Object.hash(TaskTarget, id);

  @override
  String toString() => 'TaskTarget($id)';
}

/// A whole routine, every day of it, whatever became of its day of today.
final class RoutineTarget extends TaskFormTarget {
  /// Creates the target of the routine [routineId].
  const RoutineTarget(this.routineId);

  /// The routine to change.
  final String routineId;

  @override
  bool operator ==(Object other) =>
      other is RoutineTarget && other.routineId == routineId;

  @override
  int get hashCode => Object.hash(RoutineTarget, routineId);

  @override
  String toString() => 'RoutineTarget($routineId)';
}
