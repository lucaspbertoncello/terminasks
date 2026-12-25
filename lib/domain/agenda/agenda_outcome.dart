import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// What became of a task on a day that is over.
enum AgendaOutcome {
  /// It was done.
  done(label: 'feita'),

  /// It came from a routine, and its day went by without it.
  skipped(label: 'pulada'),

  /// It is still owed.
  late(label: 'em atraso');

  const AgendaOutcome({required this.label});

  /// The word for it on screen.
  final String label;
}

/// What became of [task], on a day that is over.
AgendaOutcome outcomeOfPast(Task task) {
  if (task.status == TaskStatus.done) {
    return AgendaOutcome.done;
  }
  return task.isRoutine ? AgendaOutcome.skipped : AgendaOutcome.late;
}
