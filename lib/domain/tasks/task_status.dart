/// Where a task is in its life, in the order of the columns of the board.
enum TaskStatus {
  /// Not done on the day it was for.
  late(code: 'late', label: 'atrasado'),

  /// Not started.
  todo(code: 'todo', label: 'a fazer'),

  /// Under way.
  doing(code: 'doing', label: 'fazendo'),

  /// Finished.
  done(code: 'done', label: 'feito');

  const TaskStatus({required this.code, required this.label});

  /// What is saved for this status.
  final String code;

  /// The name of this status on screen.
  final String label;

  /// The status one step ahead, or null when there is none.
  TaskStatus? get next => switch (this) {
    TaskStatus.late || TaskStatus.todo => TaskStatus.doing,
    TaskStatus.doing => TaskStatus.done,
    TaskStatus.done => null,
  };

  /// The status one step back, or null when there is none.
  TaskStatus? get previous => switch (this) {
    TaskStatus.late || TaskStatus.todo => null,
    TaskStatus.doing => TaskStatus.todo,
    TaskStatus.done => TaskStatus.doing,
  };
}
