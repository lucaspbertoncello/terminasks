/// How much a task matters, from the least to the most.
enum TaskPriority {
  /// It may wait.
  low(level: 1, label: 'baixa'),

  /// The usual one.
  medium(level: 2, label: 'média'),

  /// It comes before the others.
  high(level: 3, label: 'alta'),

  /// Nothing comes before it.
  extreme(level: 4, label: 'extreme');

  const TaskPriority({required this.level, required this.label});

  /// The priority saved as [level]. Throws a [StateError] when there is none.
  factory TaskPriority.ofLevel(int level) {
    return values.singleWhere((priority) => priority.level == level);
  }

  /// What is saved for this priority, from 1 to 4.
  final int level;

  /// The name of this priority on screen.
  final String label;

  /// The tag of this priority, as `!alta`.
  String get tag => '!$label';
}
